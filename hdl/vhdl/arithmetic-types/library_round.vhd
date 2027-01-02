library ieee;
use ieee.std_logic_1164.all;
use ieee.fixed_pkg.all;

-- The same conversion, left to the fixed-point package of the standard.
-- A value halfway between two results goes to the even one here, and to the upper one in round_saturate.
entity library_round is
  port (
    value : in  std_logic_vector(19 downto 0);
    y     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of library_round is
  -- listing:body
  signal exact : sfixed(5 downto -14);
  signal near  : sfixed(0 downto -7);
begin
  exact <= to_sfixed(value, exact);
  near  <= resize(exact, near);
  y     <= to_slv(near);
  -- end:body
end architecture;
