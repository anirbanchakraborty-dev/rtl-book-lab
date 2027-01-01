-- The synchronous FIFO under OSVVM: its random numbers, its log and its alerts, counted per part of the testbench.
-- listing:context
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
library osvvm;
context osvvm.OsvvmContext;
use work.shared_parts.all;
-- end:context

entity osvvm_bench is
  generic (SEED : positive := 7; WORDS : positive := 1000; DETAILS : boolean := false);
end entity;

architecture test of osvvm_bench is
  constant PERIOD : time := 10 ns;
  constant LIMIT  : time := WORDS * 20 * PERIOD;
  constant DEPTH  : positive := 8;

  signal clk, rst : std_logic := '1';
  signal in_valid, in_ready, out_valid, out_ready : std_logic := '0';
  signal in_data, out_data : byte := (others => '0');
  signal count : unsigned(3 downto 0);

  -- listing:parts
  signal order_id, flags_id : AlertLogIDType;
  signal all_read : BarrierType;
  shared variable model : word_queue;
  -- end:parts
begin
  -- listing:clock
  CreateClock(clk, PERIOD);
  CreateReset(rst, '1', clk, 3 * PERIOD, 1 ns);
  -- end:clock

  dut : entity work.fifo
    generic map (ADDR_BITS => 3, WIDTH => 8)
    port map (
      clk => clk, rst => rst,
      in_valid => in_valid, in_ready => in_ready, in_data => in_data,
      out_valid => out_valid, out_ready => out_ready, out_data => out_data,
      count => count);

  -- listing:control
  control : process
  begin
    SetTestName("fifo_random");
    order_id <= NewID("Order");
    flags_id <= NewID("Flags");
    SetAlertStopCount(ERROR, 5);
    SetLogEnable(PASSED, DETAILS);
    WaitForBarrier(all_read, LIMIT);
    EndOfTestReports(TimeOut => now >= LIMIT);
    finish(GetAlertCount);
  end process;
  -- end:control

  -- listing:writer
  writer : process
    variable random  : RandomPType;
    variable longest : natural;
  begin
    random.InitSeed("writer " & to_string(SEED));
    WaitForClock(clk, rst, '0');
    for i in 0 to WORDS - 1 loop
      if i mod 50 = 0 then
        longest := random.DistValInt(((0, 2), (4, 1), (8, 1)));
      end if;
      WaitForClock(clk, random.RandInt(0, longest));
      in_valid <= '1';
      in_data  <= random.RandSlv(8);
      WaitForClock(clk, in_ready);
      in_valid <= '0';
    end loop;
    wait;
  end process;
  -- end:writer

  -- listing:reader
  reader : process
    variable random  : RandomPType;
    variable longest : natural;
  begin
    random.InitSeed("reader " & to_string(SEED));
    WaitForClock(clk, rst, '0');
    for i in 0 to WORDS - 1 loop
      if i mod 50 = 0 then
        longest := random.DistValInt(((0, 2), (4, 1), (8, 1)));
      end if;
      WaitForClock(clk, random.RandInt(0, longest));
      out_ready <= '1';
      WaitForClock(clk, out_valid);
      out_ready <= '0';
    end loop;
    WaitForBarrier(all_read);
    wait;
  end process;
  -- end:reader

  -- listing:order
  order : process (clk)
    variable expected : byte;
  begin
    if rising_edge(clk) and rst = '0' then
      if out_valid = '1' and out_ready = '1' then
        if model.length = 0 then
          Alert(order_id, to_hstring(out_data) & " came out of an empty FIFO");
        else
          model.pop(expected);
          AffirmIfEqual(order_id, out_data, expected, "word");
        end if;
      end if;
      if in_valid = '1' and in_ready = '1' then
        model.push(in_data);
      end if;
    end if;
  end process;
  -- end:order

  -- listing:flags
  flags : process (clk)
  begin
    if falling_edge(clk) and rst = '0' then
      AffirmIf(flags_id, (in_ready = '1') = (model.length < DEPTH),
               "in_ready is " & to_string(in_ready) & " with " & to_string(model.length) & " words inside");
      AffirmIf(flags_id, (out_valid = '1') = (model.length > 0),
               "out_valid is " & to_string(out_valid) & " with " & to_string(model.length) & " words inside");
    end if;
  end process;
  -- end:flags
end architecture;
