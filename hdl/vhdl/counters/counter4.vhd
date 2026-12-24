library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter4 is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    en    : in  std_logic;
    count : out std_logic_vector(3 downto 0);
    carry : out std_logic
  );
end entity;

architecture rtl of counter4 is
  signal value : unsigned(3 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        value <= (others => '0');
      elsif en = '1' then
        value <= value + 1;
      end if;
    end if;
  end process;

  count <= std_logic_vector(value);
  carry <= '1' when en = '1' and value = 15 else '0';

end architecture;
