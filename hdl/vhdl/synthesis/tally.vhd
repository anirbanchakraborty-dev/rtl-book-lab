library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tally is
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    add    : in  std_logic;
    amount : in  unsigned(3 downto 0);
    total  : out unsigned(3 downto 0)
  );
end entity;

architecture rtl of tally is
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        total <= "0000";
      elsif add = '1' then
        total <= total + amount;
      end if;
    end if;
  end process;

end architecture;
