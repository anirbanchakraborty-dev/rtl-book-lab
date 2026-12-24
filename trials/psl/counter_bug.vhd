-- Planted bug: the counter counts while the enable is low.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    en    : in  std_logic;
    count : out std_logic_vector(1 downto 0)
  );
end entity;

architecture rtl of counter is
  signal value    : unsigned(1 downto 0);
  signal previous : unsigned(1 downto 0);
begin
  process (clk)
  begin
    if rising_edge(clk) then
      previous <= value;
      if rst = '1' then
        value <= "00";
      elsif en = '0' then
        value <= value + 1;
      end if;
    end if;
  end process;

  count <= std_logic_vector(value);

  -- psl default clock is rising_edge(clk);
  -- psl hold_p : assert always {rst = '0' and en = '0'} |=> {value = previous};
  -- psl wrap_c : cover {value = "11"; value = "00"};
end architecture;
