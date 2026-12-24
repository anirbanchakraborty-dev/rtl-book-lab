library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pick_sum is
  port (
    use_b : in  std_logic;
    a     : in  unsigned(7 downto 0);
    b     : in  unsigned(7 downto 0);
    c     : in  unsigned(7 downto 0);
    y     : out unsigned(7 downto 0)
  );
end entity;

architecture rtl of pick_sum is
begin

  process (a, b, c)
  begin
    if use_b = '1' then
      y <= b + c;
    else
      y <= a + c;
    end if;
  end process;

end architecture;
