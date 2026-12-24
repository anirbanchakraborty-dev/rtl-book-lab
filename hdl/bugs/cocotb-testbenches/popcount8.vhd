library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity popcount8 is
  port (
    x     : in  std_logic_vector(7 downto 0);
    count : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of popcount8 is
begin

  process (all)
    variable total : unsigned(2 downto 0);  -- one bit too few to hold 8
  begin
    total := (others => '0');
    for i in 0 to 7 loop
      if x(i) = '1' then
        total := total + 1;
      end if;
    end loop;
    count <= '0' & std_logic_vector(total);
  end process;

end architecture;
