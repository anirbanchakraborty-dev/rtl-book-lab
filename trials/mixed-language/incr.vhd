-- The combinational part, in VHDL: add one.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity incr is
  port (
    a : in  std_logic_vector(3 downto 0);
    y : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl_add of incr is
begin
  y <= std_logic_vector(unsigned(a) + 1);
end architecture;
