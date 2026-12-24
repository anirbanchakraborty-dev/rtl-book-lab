library ieee;
use ieee.std_logic_1164.all;

entity register8_sync is
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    en  : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of register8_sync is
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        q <= d;
      elsif rst = '1' then
        q <= (others => '0');
      end if;
    end if;
  end process;

end architecture;
