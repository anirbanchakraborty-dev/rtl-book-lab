-- Does not compile: the signal b is declared nowhere.
library ieee;
use ieee.std_logic_1164.all;

entity step is
  generic (
    WIDTH : positive := 8;
    STEP  : natural  := 1
  );
  port (
    clk : in  std_logic;
    a   : in  std_logic_vector(WIDTH - 1 downto 0);
    y   : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of step is
begin
  y <= b;
end architecture;
