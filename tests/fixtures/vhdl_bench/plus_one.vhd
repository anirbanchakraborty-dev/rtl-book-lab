library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity plus_one is
  port (a : in unsigned(3 downto 0); y : out unsigned(3 downto 0));
end entity;

architecture rtl of plus_one is
begin
  y <= a + 1;
end architecture;
