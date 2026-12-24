library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decode8 is
  port (
    a : in  std_logic_vector(2 downto 0);
    y : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of decode8 is
begin

  process (all)
  begin
    y <= "00000001";  -- line 0 should start at 0 like the others
    y(to_integer(unsigned(a))) <= '1';
  end process;

end architecture;
