library ieee;
use ieee.std_logic_1164.all;

entity invert is
  generic (WIDTH : positive := 8);
  port (
    a : in  std_logic_vector(WIDTH - 1 downto 0);
    y : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of invert is
begin
  y <= not a;
end architecture;
