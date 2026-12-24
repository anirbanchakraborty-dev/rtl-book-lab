library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sum3 is
  port (
    clk : in  std_logic;
    a   : in  unsigned(7 downto 0);
    b   : in  unsigned(7 downto 0);
    c   : in  unsigned(7 downto 0);
    sum : out unsigned(9 downto 0)
  );
end entity;

architecture rtl of sum3 is
  signal total : unsigned(9 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      total <= ("00" & a) + b;
      sum   <= total + c;
    end if;
  end process;

end architecture;
