library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library uvvm_util;
context uvvm_util.uvvm_util_context;

entity plus_one_uvvm is
end entity;

architecture test of plus_one_uvvm is
  signal a, y : unsigned(3 downto 0) := (others => '0');
begin
  dut : entity work.plus_one
    port map (a => a, y => y);

  process
  begin
    for i in 0 to 15 loop
      a <= to_unsigned(i, 4);
      wait for 1 ns;
      check_value(y, to_unsigned((i + 1) mod 16, 4), ERROR, "sum");
    end loop;
    report_alert_counters(FINAL);
    std.env.stop;
  end process;
end architecture;
