library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter3 is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    count : out unsigned(2 downto 0)
  );
end entity;

architecture rtl of counter3 is
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        count <= (others => '0');
      else
        count <= count + 1;
      end if;
    end if;
  end process;

end architecture;
