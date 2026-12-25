-- A pass-through whose own check fires while the test looks only at the output.
library ieee;
use ieee.std_logic_1164.all;

entity limit is
  port (
    clk : in  std_logic;
    a   : in  std_logic_vector(3 downto 0);
    y   : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of limit is
begin
  y <= a;

  process (clk)
  begin
    if rising_edge(clk) then
      assert a /= "1001" report "a is nine" severity error;
    end if;
  end process;
end architecture;
