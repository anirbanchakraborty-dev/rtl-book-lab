library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decode8 is
  port (
    a : in  std_logic_vector(2 downto 0);
    y : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of decode8 is
begin

  process (all)
  begin
    y <= (others => '0');
    y(to_integer(unsigned(a))) <= '1';
  end process;

end architecture;
