library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity delay2 is
  port (
    clk : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of delay2 is
  signal middle : std_logic_vector(7 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      middle <= d;
    end if;
  end process;

  process (clk)
  begin
    if rising_edge(clk) then
      q <= middle;
    end if;
  end process;

end architecture;
