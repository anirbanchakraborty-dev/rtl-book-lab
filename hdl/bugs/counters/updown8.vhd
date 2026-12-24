library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity updown8 is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    load  : in  std_logic;
    start : in  std_logic_vector(7 downto 0);
    en    : in  std_logic;
    down  : in  std_logic;
    count : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of updown8 is
  signal value : unsigned(7 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        value <= (others => '0');
      elsif en = '1' then
        if down = '1' then
          value <= value - 1;
        else
          value <= value + 1;
        end if;
      elsif load = '1' then
        value <= unsigned(start);
      end if;
    end if;
  end process;

  count <= std_logic_vector(value);

end architecture;
