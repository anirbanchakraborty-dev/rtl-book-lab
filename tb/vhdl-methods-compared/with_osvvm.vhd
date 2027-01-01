-- The common test of the FIFO with OSVVM: random numbers, scoreboard, affirmations and barriers.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;

library osvvm;
context osvvm.OsvvmContext;
use osvvm.ScoreboardPkg_slv.all;

entity with_osvvm is
  generic (SEED : positive := 7; PACKETS : natural := 40);
end entity;

architecture test of with_osvvm is
  constant PERIOD : time     := 10 ns;
  constant DEPTH  : positive := 8;
  constant LIMIT  : time     := (60 + 10 * PACKETS) * 50 * PERIOD;

  signal clk, rst                                 : std_logic := '1';
  signal in_valid, in_ready, out_valid, out_ready : std_logic := '0';
  signal in_data, out_data                        : std_logic_vector(7 downto 0) := x"00";
  signal count                                    : unsigned(3 downto 0);
  signal words                                    : ScoreboardIDType;
  signal flags_id                                 : AlertLogIDType;
  signal part_done, all_done                      : BarrierType;
begin
  CreateClock(clk, PERIOD);
  CreateReset(rst, '1', clk, 4 * PERIOD, 1 ns);

  dut : entity work.fifo
    port map (clk => clk, rst => rst, in_valid => in_valid, in_ready => in_ready, in_data => in_data,
              out_valid => out_valid, out_ready => out_ready, out_data => out_data, count => count);

  control : process
  begin
    SetTestName("with_osvvm");
    words    <= NewID("Words");
    flags_id <= NewID("Flags");
    SetAlertStopCount(ERROR, 1);
    WaitForBarrier(all_done, LIMIT);
    EndOfTestReports(TimeOut => now >= LIMIT);
    finish(GetAlertCount);
  end process;

  -- listing:sender
  sender : process
    variable random : RandomPType;

    procedure send(length : positive; pauses : boolean) is
    begin
      for i in 1 to length loop
        if pauses then
          WaitForClock(clk, maximum(0, random.RandInt(-4, 5)));
        end if;
        in_data  <= random.RandSlv(8);
        in_valid <= '1';
        wait for 0 ns;
        Push(words, in_data);
        WaitForClock(clk, in_ready);
        in_valid <= '0';
      end loop;
    end procedure;
  begin
    random.InitSeed("sender " & to_string(SEED));
    WaitForClock(clk, rst, '0');
    send(12, pauses => false);
    WaitForBarrier(part_done);
    send(48, pauses => false);
    WaitForBarrier(part_done);
    for i in 1 to PACKETS loop
      send(10, pauses => true);
    end loop;
    wait;
  end process;
  -- end:sender

  receiver : process
    variable random : RandomPType;

    procedure receive(length : positive; pauses : boolean) is
    begin
      for i in 1 to length loop
        if pauses then
          WaitForClock(clk, maximum(0, random.RandInt(-4, 5)));
        end if;
        out_ready <= '1';
        WaitForClock(clk, out_valid);
        Check(words, out_data);
        out_ready <= '0';
      end loop;
    end procedure;
  begin
    random.InitSeed("receiver " & to_string(SEED));
    WaitForClock(clk, rst, '0');
    WaitForClock(clk, 20);
    receive(12, pauses => false);
    WaitForBarrier(part_done);
    receive(48, pauses => false);
    WaitForBarrier(part_done);
    for i in 1 to PACKETS loop
      WaitForClock(clk, random.RandInt(0, 12));
      receive(10, pauses => true);
    end loop;
    WaitForBarrier(all_done);
    wait;
  end process;

  flags : process (clk)
    variable level : natural := 0;
  begin
    if rising_edge(clk) and rst = '0' then
      if in_valid and in_ready then
        level := level + 1;
      end if;
      if out_valid and out_ready then
        level := level - 1;
      end if;
    elsif falling_edge(clk) and rst = '0' then
      AffirmIf(flags_id, (in_ready = '1') = (level < DEPTH),
               "in_ready is " & to_string(in_ready) & " with " & to_string(level) & " words inside");
      AffirmIf(flags_id, (out_valid = '1') = (level > 0),
               "out_valid is " & to_string(out_valid) & " with " & to_string(level) & " words inside");
    end if;
  end process;
end architecture;
