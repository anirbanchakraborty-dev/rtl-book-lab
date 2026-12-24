library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity shift8 is
  port (
    data       : in  std_logic_vector(7 downto 0);
    amount     : in  std_logic_vector(2 downto 0);
    right      : in  std_logic;
    arithmetic : in  std_logic;
    result     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of shift8 is
begin

  process (all)
    variable places : natural range 0 to 7;
  begin
    places := to_integer(unsigned(amount));
    if right = '0' then
      result <= std_logic_vector(shift_left(unsigned(data), places));
    elsif arithmetic = '1' then
      result <= std_logic_vector(shift_right(unsigned(data), places));
    else
      result <= std_logic_vector(shift_right(unsigned(data), places));
    end if;
  end process;

end architecture;
