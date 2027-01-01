-- The synchronous FIFO with random words and pauses, a queue as its model and one counter for all errors.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.shared_parts.all;

entity random_bench is
  generic (SEED : positive := 7; WORDS : positive := 1000);
end entity;

architecture test of random_bench is
  constant PERIOD : time := 10 ns;
  constant DEPTH  : positive := 8;

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal in_valid, in_ready, out_valid, out_ready : std_logic := '0';
  signal in_data, out_data : byte := (others => '0');
  signal count : unsigned(3 downto 0);

  -- listing:shared
  shared variable errors : error_counter;
  shared variable model  : word_queue;
  signal compared : natural := 0;
  -- end:shared

  procedure pause(cycles : natural) is
  begin
    for i in 1 to cycles loop
      wait until rising_edge(clk);
    end loop;
  end procedure;
begin
  clk <= not clk after PERIOD / 2;
  rst <= '1', '0' after 3 * PERIOD;

  dut : entity work.fifo
    generic map (ADDR_BITS => 3, WIDTH => 8)
    port map (
      clk => clk, rst => rst,
      in_valid => in_valid, in_ready => in_ready, in_data => in_data,
      out_valid => out_valid, out_ready => out_ready, out_data => out_data,
      count => count);

  -- listing:writer
  writer : process
    variable random  : random_source;
    variable longest : natural;
  begin
    random.start(SEED);
    wait until rising_edge(clk) and rst = '0';
    for i in 0 to WORDS - 1 loop
      if i mod 50 = 0 then
        longest := 4 * random.number(0, 2);
      end if;
      pause(random.number(0, longest));
      in_valid <= '1';
      in_data  <= random.word;
      wait until rising_edge(clk) and in_ready = '1';
      in_valid <= '0';
    end loop;
    wait;
  end process;
  -- end:writer

  -- listing:reader
  reader : process
    variable random  : random_source;
    variable longest : natural;
  begin
    random.start(SEED + 1000);
    wait until rising_edge(clk) and rst = '0';
    for i in 0 to WORDS - 1 loop
      if i mod 50 = 0 then
        longest := 4 * random.number(0, 2);
      end if;
      pause(random.number(0, longest));
      out_ready <= '1';
      wait until rising_edge(clk) and out_valid = '1';
      out_ready <= '0';
    end loop;
    wait;
  end process;
  -- end:reader

  -- listing:scoreboard
  scoreboard : process (clk)
    variable expected : byte;
  begin
    if rising_edge(clk) and rst = '0' then
      if out_valid = '1' and out_ready = '1' then
        if model.length = 0 then
          errors.add(to_hstring(out_data) & " came out of an empty FIFO");
        else
          model.pop(expected);
          if out_data /= expected then
            errors.add(to_hstring(out_data) & " came out instead of " & to_hstring(expected));
          end if;
        end if;
        compared <= compared + 1;
      end if;
      if in_valid = '1' and in_ready = '1' then
        model.push(in_data);
      end if;
    end if;
  end process;
  -- end:scoreboard

  -- listing:level
  level : process (clk)
    variable seen : integer_vector(0 to DEPTH) := (others => 0);
  begin
    if falling_edge(clk) and rst = '0' then
      if (in_ready = '1') /= (model.length < DEPTH) then
        errors.add("in_ready is " & to_string(in_ready) & " with " & to_string(model.length) & " words inside");
      elsif (out_valid = '1') /= (model.length > 0) then
        errors.add("out_valid is " & to_string(out_valid) & " with " & to_string(model.length) & " words inside");
      else
        seen(model.length) := seen(model.length) + 1;
      end if;
      if compared = WORDS then
        for n in seen'range loop
          report to_string(n) & " words inside: " & to_string(seen(n)) & " cycles";
        end loop;
      end if;
    end if;
  end process;
  -- end:level

  -- listing:ending
  ending : process
  begin
    wait until compared = WORDS for WORDS * 30 * PERIOD;
    if compared < WORDS then
      errors.add("only " & to_string(compared) & " words came out");
    end if;
    wait until rising_edge(clk);
    if errors.count > 0 then
      report "errors: " & to_string(errors.count);
      finish(1);
    end if;
    report "pass: " & to_string(compared) & " words compared";
    finish;
  end process;
  -- end:ending
end architecture;
