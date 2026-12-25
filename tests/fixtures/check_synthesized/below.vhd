-- A register with a check of its own, for the stages that build a circuit.
library ieee;
use ieee.std_logic_1164.all;

entity below is
  port (
    clk : in  std_logic;
    d   : in  std_logic_vector(3 downto 0);
    q   : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of below is
begin
  process (clk)
  begin
    if rising_edge(clk) then
      q <= d;
      assert d /= "1001" report "d is nine" severity error;
    end if;
  end process;
end architecture;
