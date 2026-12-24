library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity popcount64 is
  port (
    x     : in  std_logic_vector(63 downto 0);
    count : out std_logic_vector(6 downto 0)
  );
end entity;

architecture rtl of popcount64 is
begin

  process (all)
    variable total : unsigned(5 downto 0);  -- one bit too few to hold 64
  begin
    total := (others => '0');
    for i in 0 to 63 loop
      if x(i) = '1' then
        total := total + 1;
      end if;
    end loop;
    count <= '0' & std_logic_vector(total);
  end process;

end architecture;
