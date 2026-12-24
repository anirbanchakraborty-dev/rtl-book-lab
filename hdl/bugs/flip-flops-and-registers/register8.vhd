-- Planted fault: the enable reaches only the lower four bits.
library ieee;
use ieee.std_logic_1164.all;

entity register8 is
  port (
    clk : in  std_logic;
    en  : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of register8 is
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        q(3 downto 0) <= d(3 downto 0);
      end if;
      q(7 downto 4) <= d(7 downto 4);
    end if;
  end process;

end architecture;
