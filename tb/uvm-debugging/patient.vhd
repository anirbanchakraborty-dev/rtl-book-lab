-- A VHDL testbench that knows when its work is done, and that notices when nothing moves.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity patient is
end entity;

architecture sim of patient is
  constant PERIOD : time     := 10 ns;
  constant WORDS  : positive := 100;

  signal clk       : std_logic := '0';
  signal rst       : std_logic := '1';
  signal in_valid  : std_logic := '0';
  signal in_ready  : std_logic;
  signal in_data   : std_logic_vector(7 downto 0) := (others => '0');
  signal out_valid : std_logic;
  signal out_ready : std_logic := '0';
  signal out_data  : std_logic_vector(7 downto 0);

  -- listing:busy
  signal busy : std_logic;  -- '1' while any process still has work
  -- end:busy
  signal compared : natural := 0;
begin
  clk <= not clk after PERIOD / 2;
  rst <= '0' after 2 * PERIOD + PERIOD / 4;

  dut : entity work.fifo
    port map (clk => clk, rst => rst, in_valid => in_valid, in_ready => in_ready, in_data => in_data,
              out_valid => out_valid, out_ready => out_ready, out_data => out_data, count => open);

  -- listing:sender
  sender : process
  begin
    busy <= '1';
    wait until rising_edge(clk) and rst = '0';
    for i in 0 to WORDS - 1 loop
      in_data  <= std_logic_vector(to_unsigned(i, 8));
      in_valid <= '1';
      wait until rising_edge(clk) and in_ready = '1';
    end loop;
    in_valid <= '0';
    busy     <= 'L';  -- this process has nothing left to do
    wait;
  end process;
  -- end:sender

  receiver : process
    variable cycle : natural := 0;
    variable got   : natural := 0;
  begin
    busy <= '1';
    while got < WORDS loop
      wait until rising_edge(clk);
      if out_valid = '1' and out_ready = '1' then
        assert unsigned(out_data) = got
          report "expected " & to_string(got) & ", but got " & to_string(to_integer(unsigned(out_data)))
          severity error;
        got      := got + 1;
        compared <= got;
      end if;
      cycle     := cycle + 1;
      out_ready <= '1' when cycle mod 3 = 0 else '0';
    end loop;
    out_ready <= '0';
    busy      <= 'L';
    wait;
  end process;

  -- listing:watch
  stall : process
    constant PATIENCE : time := 100 * PERIOD;
    variable since    : time;
  begin
    since := now;
    wait until rising_edge(clk) and in_valid = '1' and in_ready = '1' for PATIENCE;
    if busy = '1' and now - since = PATIENCE then
      report "no word has gone in for 100 cycles, " & to_string(compared) & " words are out" severity failure;
    end if;
  end process;

  ending : process
  begin
    wait until rst = '0';
    wait until busy = 'L';
    report "pass: " & to_string(compared) & " words compared";
    std.env.finish;
  end process;
  -- end:watch
end architecture;
