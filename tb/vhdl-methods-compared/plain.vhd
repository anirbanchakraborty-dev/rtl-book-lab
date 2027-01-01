-- The common test of the FIFO with nothing but the standard packages of VHDL.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use std.env.finish;

entity plain is
  generic (SEED : positive := 7; PACKETS : natural := 40);
end entity;

architecture test of plain is
  constant PERIOD : time     := 10 ns;
  constant DEPTH  : positive := 8;
  constant WORDS  : positive := 60 + 10 * PACKETS;

  type word_list is array (natural range <>) of std_logic_vector(7 downto 0);

  signal clk, rst                                 : std_logic := '1';
  signal in_valid, in_ready, out_valid, out_ready : std_logic := '0';
  signal in_data, out_data                        : std_logic_vector(7 downto 0) := x"00";
  signal count                                    : unsigned(3 downto 0);
  signal expected                                 : word_list(0 to WORDS - 1);
  signal received                                 : natural := 0;

  -- listing:draw
  procedure draw(variable seed1, seed2 : inout positive; low, high : integer; variable number : out integer) is
    variable x : real;
  begin
    uniform(seed1, seed2, x);
    number := low + integer(floor(x * real(high - low + 1)));
  end procedure;
  -- end:draw

  procedure wait_cycles(n : integer) is
  begin
    for i in 1 to n loop
      wait until rising_edge(clk);
    end loop;
  end procedure;
begin
  clk <= not clk after PERIOD / 2;
  rst <= '0' after 4 * PERIOD + 1 ns;

  dut : entity work.fifo
    port map (clk => clk, rst => rst, in_valid => in_valid, in_ready => in_ready, in_data => in_data,
              out_valid => out_valid, out_ready => out_ready, out_data => out_data, count => count);

  -- listing:sender
  sender : process
    variable seed1 : positive := SEED;
    variable seed2 : positive := 1;
    variable sent  : natural  := 0;

    procedure send(length : positive; pauses : boolean) is
      variable number : integer;
    begin
      for i in 1 to length loop
        if pauses then
          draw(seed1, seed2, -4, 5, number);
          wait_cycles(number);
        end if;
        draw(seed1, seed2, 0, 255, number);
        in_data        <= std_logic_vector(to_unsigned(number, 8));
        expected(sent) <= std_logic_vector(to_unsigned(number, 8));
        in_valid       <= '1';
        wait until rising_edge(clk) and in_ready = '1';
        in_valid <= '0';
        sent     := sent + 1;
      end loop;
    end procedure;
  begin
    wait until rst = '0';
    send(12, pauses => false);
    wait until received = 12;
    send(48, pauses => false);
    wait until received = 60;
    for i in 1 to PACKETS loop
      send(10, pauses => true);
    end loop;
    wait;
  end process;
  -- end:sender

  receiver : process
    variable seed1 : positive := SEED;
    variable seed2 : positive := 2;
    variable taken : natural  := 0;
    variable gap   : integer;

    procedure receive(length : positive; pauses : boolean) is
      variable number : integer;
    begin
      for i in 1 to length loop
        if pauses then
          draw(seed1, seed2, -4, 5, number);
          wait_cycles(number);
        end if;
        out_ready <= '1';
        wait until rising_edge(clk) and out_valid = '1';
        assert out_data = expected(taken)
          report "word " & to_string(taken) & " is " & to_hstring(out_data) & ", expected " & to_hstring(expected(taken))
          severity failure;
        out_ready <= '0';
        taken     := taken + 1;
        received  <= taken;
      end loop;
    end procedure;
  begin
    wait until rst = '0';
    wait_cycles(20);
    receive(12, pauses => false);
    receive(48, pauses => false);
    for i in 1 to PACKETS loop
      draw(seed1, seed2, 0, 12, gap);
      wait_cycles(gap);
      receive(10, pauses => true);
    end loop;
    report "pass: " & to_string(taken) & " words, seed " & to_string(SEED);
    finish;
  end process;

  -- listing:flags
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
      assert (in_ready = '1') = (level < DEPTH)
        report "in_ready is " & to_string(in_ready) & " with " & to_string(level) & " words inside" severity failure;
      assert (out_valid = '1') = (level > 0)
        report "out_valid is " & to_string(out_valid) & " with " & to_string(level) & " words inside" severity failure;
    end if;
  end process;
  -- end:flags

  watchdog : process
  begin
    wait for WORDS * 50 * PERIOD;
    report "the test hangs" severity failure;
  end process;
end architecture;
