library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The average of two signed numbers, rounded down.
entity average is
  port (
    a : in  std_logic_vector(7 downto 0);
    b : in  std_logic_vector(7 downto 0);
    y : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of average is
  -- listing:body
  signal sum : signed(8 downto 0);
begin
  sum <= resize(signed(a), 9) + resize(signed(b), 9);
  y   <= std_logic_vector(sum(8 downto 1));
  -- end:body
end architecture;
