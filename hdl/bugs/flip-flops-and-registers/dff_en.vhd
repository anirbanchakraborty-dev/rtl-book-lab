-- Planted fault: q goes to 0 when en is 0, instead of keeping its value.
library ieee;
use ieee.std_logic_1164.all;

entity dff_en is
  port (
    clk : in  std_logic;
    en  : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic
  );
end entity;

architecture rtl of dff_en is
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        q <= d;
      else
        q <= '0';
      end if;
    end if;
  end process;

end architecture;
