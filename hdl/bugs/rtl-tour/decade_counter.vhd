library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decade_counter is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    en    : in  std_logic;
    count : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of decade_counter is
  signal value : unsigned(3 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        value <= to_unsigned(0, 4);
      elsif en = '1' then
        if value = 10 then
          value <= to_unsigned(0, 4);
        else
          value <= value + 1;
        end if;
      end if;
    end if;
  end process;

  count <= std_logic_vector(value);

end architecture;
