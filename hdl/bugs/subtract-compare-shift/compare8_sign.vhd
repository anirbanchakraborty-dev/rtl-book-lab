library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity compare8 is
  port (
    a         : in  std_logic_vector(7 downto 0);
    b         : in  std_logic_vector(7 downto 0);
    is_signed : in  std_logic;
    equal     : out std_logic;
    less      : out std_logic
  );
end entity;

architecture rtl of compare8 is
  signal difference : unsigned(7 downto 0);
begin

  difference <= unsigned(a) - unsigned(b);
  equal <= '1' when a = b else '0';

  process (all)
  begin
    less <= '0';
    if is_signed = '1' then
      if difference(7) = '1' then
        less <= '1';
      end if;
    elsif unsigned(a) < unsigned(b) then
      less <= '1';
    end if;
  end process;

end architecture;
