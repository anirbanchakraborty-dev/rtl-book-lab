-- Counter testbench using the UVVM utility library.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library uvvm_util;
context uvvm_util.uvvm_util_context;

entity tb is
end entity;

architecture sim of tb is
  signal clk   : std_logic := '0';
  signal rst   : std_logic := '1';
  signal en    : std_logic := '0';
  signal count : std_logic_vector(1 downto 0);
  signal done  : boolean := false;
begin
  dut : entity work.counter port map (clk => clk, rst => rst, en => en, count => count);

  clk <= not clk after 5 ns when not done else '0';

  stimulus : process
    procedure step(constant enable : std_logic; constant expected : natural; constant msg : string) is
    begin
      wait until falling_edge(clk);
      en <= enable;
      wait until rising_edge(clk);
      wait for 1 ns;
      check_value(count, std_logic_vector(to_unsigned(expected, 2)), ERROR, msg);
    end procedure;
  begin
    set_alert_stop_limit(ERROR, 0);
    log(ID_LOG_HDR, "Reset, then count and hold");
    wait until rising_edge(clk);
    wait until falling_edge(clk);
    rst <= '0';
    step('0', 0, "hold at zero");
    step('1', 1, "count to one");
    step('1', 2, "count to two");
    step('0', 2, "hold at two");
    step('1', 3, "count to three");
    step('1', 0, "wrap");
    report_alert_counters(FINAL);
    done <= true;
    wait;
  end process;
end architecture;
