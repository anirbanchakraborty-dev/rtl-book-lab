library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library osvvm;
context osvvm.OsvvmContext;

entity plus_one_osvvm is
end entity;

architecture test of plus_one_osvvm is
  signal a, y : unsigned(3 downto 0) := (others => '0');
begin
  dut : entity work.plus_one port map (a => a, y => y);

  process
  begin
    SetTestName("plus_one_osvvm");
    for i in 0 to 15 loop
      a <= to_unsigned(i, 4);
      wait for 1 ns;
    end loop;
    EndOfTestReports;
    std.env.stop;
  end process;
end architecture;
