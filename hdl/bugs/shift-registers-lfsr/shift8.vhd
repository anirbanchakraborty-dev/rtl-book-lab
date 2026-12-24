library ieee;
use ieee.std_logic_1164.all;

entity shift8 is
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    en  : in  std_logic;
    sin : in  std_logic;
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of shift8 is
  signal bits : std_logic_vector(7 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        bits <= (others => '0');
      elsif en = '1' then
        bits <= sin & bits(7 downto 1);
      end if;
    end if;
  end process;

  q <= bits;

end architecture;
