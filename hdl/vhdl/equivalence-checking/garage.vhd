-- Cars in a garage: full is worked out from the count.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity garage is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    enter : in  std_logic;
    leave : in  std_logic;
    cars  : out unsigned(3 downto 0);
    full  : out std_logic
  );
end entity;

architecture rtl of garage is
  constant PLACES : natural := 12;
  signal arrives, departs : std_logic;
begin
  -- listing:full
  full    <= '1' when cars = PLACES else '0';
  -- end:full
  arrives <= enter and not full;
  departs <= leave when cars /= 0 else '0';

  count : process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cars <= (others => '0');
      elsif arrives = '1' and departs = '0' then
        cars <= cars + 1;
      elsif departs = '1' and arrives = '0' then
        cars <= cars - 1;
      end if;
    end if;
  end process;
end architecture;
