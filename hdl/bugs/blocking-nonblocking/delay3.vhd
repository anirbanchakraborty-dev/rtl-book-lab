library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity delay3 is
  port (
    clk : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of delay3 is
begin

  process (clk)
    variable first, second : std_logic_vector(7 downto 0);
  begin
    if rising_edge(clk) then
      first  := d;
      second := first;
      q      <= second;
    end if;
  end process;

end architecture;
