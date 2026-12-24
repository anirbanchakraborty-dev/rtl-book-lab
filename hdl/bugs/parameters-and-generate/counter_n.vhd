library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_n is
  generic (
    WIDTH : positive := 8
  );
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    en    : in  std_logic;
    count : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of counter_n is
  signal value : unsigned(WIDTH - 1 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        value <= (others => '0');
      elsif en = '1' then
        value(7 downto 0) <= value(7 downto 0) + 1;  -- fault: eight bits, whatever WIDTH is
      end if;
    end if;
  end process;

  count <= std_logic_vector(value);

end architecture;
