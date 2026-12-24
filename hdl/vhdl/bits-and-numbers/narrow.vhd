library ieee;
use ieee.std_logic_1164.all;

entity narrow is
  port (
    x             : in  std_logic_vector(7 downto 0);
    low           : out std_logic_vector(3 downto 0);
    fits_unsigned : out std_logic;
    fits_signed   : out std_logic
  );
end entity;

architecture rtl of narrow is
begin

  low           <= x(3 downto 0);
  fits_unsigned <= '1' when x(7 downto 4) = "0000" else '0';
  fits_signed   <= '1' when x(7 downto 3) = "00000" or x(7 downto 3) = "11111" else '0';

end architecture;
