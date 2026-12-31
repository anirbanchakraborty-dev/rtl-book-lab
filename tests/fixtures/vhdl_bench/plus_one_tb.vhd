library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity plus_one_tb is
end entity;

architecture test of plus_one_tb is
  signal a, y : unsigned(3 downto 0) := (others => '0');
begin
  dut : entity work.plus_one port map (a => a, y => y);

  process
  begin
    for i in 0 to 15 loop
      a <= to_unsigned(i, 4);
      wait for 1 ns;
      assert y = to_unsigned((i + 1) mod 16, 4) report "wrong sum" severity failure;
    end loop;
    report "pass: 16 values checked";
    wait;
  end process;
end architecture;
