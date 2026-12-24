-- Planted fault: a latch, which follows d for as long as clk is 1.
library ieee;
use ieee.std_logic_1164.all;

entity dff is
  port (
    clk : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic
  );
end entity;

architecture rtl of dff is
begin

  process (all)
  begin
    if clk = '1' then
      q <= d;
    end if;
  end process;

end architecture;
