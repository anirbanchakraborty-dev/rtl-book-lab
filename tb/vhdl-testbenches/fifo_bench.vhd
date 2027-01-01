-- A self-checking testbench for the synchronous FIFO, with its words and pauses in a file.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use std.textio.all;
use work.fifo_script.all;

-- listing:entity
entity fifo_bench is
  generic (SCRIPT : string := "script.txt");
end entity;
-- end:entity

architecture test of fifo_bench is
  constant PERIOD : time := 10 ns;
  constant DEPTH  : positive := 8;

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal in_valid, in_ready, out_valid, out_ready : std_logic := '0';
  signal in_data, out_data : byte := (others => '0');
  signal count : unsigned(3 downto 0);

  -- listing:put
  procedure put(word : byte; signal valid : out std_logic; signal data : out byte) is
  begin
    valid <= '1';
    data  <= word;
    wait until rising_edge(clk) and in_ready = '1';
    valid <= '0';
  end procedure;
  -- end:put

  -- listing:get
  procedure get(word : out byte; signal ready : out std_logic) is
  begin
    ready <= '1';
    wait until rising_edge(clk) and out_valid = '1';
    word := out_data;
    ready <= '0';
  end procedure;

  procedure pause(cycles : natural) is
  begin
    for i in 1 to cycles loop
      wait until rising_edge(clk);
    end loop;
  end procedure;
  -- end:get
begin
  -- listing:clock
  clk <= not clk after PERIOD / 2;
  rst <= '1', '0' after 3 * PERIOD;

  dut : entity work.fifo
    generic map (ADDR_BITS => 3, WIDTH => 8)
    port map (
      clk => clk, rst => rst,
      in_valid => in_valid, in_ready => in_ready, in_data => in_data,
      out_valid => out_valid, out_ready => out_ready, out_data => out_data,
      count => count);
  -- end:clock

  -- listing:writer
  writer : process
    file moves : text open read_mode is SCRIPT;
    variable number : natural := 0;
    variable found  : boolean;
    variable what   : step;
  begin
    wait until rising_edge(clk) and rst = '0';
    loop
      next_step(moves, number, found, what);
      exit when not found;
      pause(what.before_in);
      put(what.word, in_valid, in_data);
    end loop;
    wait;
  end process;
  -- end:writer

  -- listing:reader
  reader : process
    file moves : text open read_mode is SCRIPT;
    variable number, words, errors : natural := 0;
    variable found : boolean;
    variable what  : step;
    variable word  : byte;
  begin
    wait until rising_edge(clk) and rst = '0';
    loop
      next_step(moves, number, found, what);
      exit when not found;
      pause(what.before_out);
      get(word, out_ready);
      words := words + 1;
      if word /= what.word then
        errors := errors + 1;
        report "line " & to_string(number) & ": " & to_hstring(word) & " came out instead of "
          & to_hstring(what.word) severity error;
      end if;
    end loop;
    pause(DEPTH);
    if out_valid = '1' then
      errors := errors + 1;
      report "a word is left in the FIFO" severity error;
    end if;
    if errors > 0 then
      report "errors: " & to_string(errors) & " in " & to_string(words) & " words";
      finish(1);
    end if;
    report "pass: " & to_string(words) & " words compared";
    finish;
  end process;
  -- end:reader

  -- listing:level
  level : process (clk)
    variable inside : natural := 0;
  begin
    if rising_edge(clk) and rst = '0' then
      assert (in_ready = '1') = (inside < DEPTH)
        report "in_ready is " & to_string(in_ready) & " with " & to_string(inside) & " words inside" severity failure;
      assert (out_valid = '1') = (inside > 0)
        report "out_valid is " & to_string(out_valid) & " with " & to_string(inside) & " words inside" severity failure;
      assert count = inside
        report "count is " & to_string(to_integer(count)) & " with " & to_string(inside) & " words inside" severity failure;
      if in_valid = '1' and in_ready = '1' then
        inside := inside + 1;
      end if;
      if out_valid = '1' and out_ready = '1' then
        inside := inside - 1;
      end if;
    end if;
  end process;
  -- end:level

  -- listing:limit
  limit : process
  begin
    wait for 1000 * PERIOD;
    report "no end after 1000 cycles" severity failure;
  end process;
  -- end:limit
end architecture;
