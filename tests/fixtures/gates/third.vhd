library ieee;
use ieee.std_logic_1164.all;

entity third is
  port (
    sel : in  std_logic_vector(1 downto 0);
    y   : out std_logic
  );
end entity;

architecture rtl of third is
begin
  y <= '1' when sel = "10" else '0';
end architecture;
