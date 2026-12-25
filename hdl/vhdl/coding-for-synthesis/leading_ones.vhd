library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The number of ones at the front of a byte.
entity leading_ones is
  port (
    data : in  std_logic_vector(7 downto 0);
    ones : out unsigned(3 downto 0)
  );
end entity;

architecture rtl of leading_ones is
begin

  -- listing:loop
  process (all)
    variable count : unsigned(3 downto 0);
  begin
    count := to_unsigned(0, 4);
    for i in 7 downto 0 loop
      exit when data(i) = '0';
      count := count + 1;
    end loop;
    ones <= count;
  end process;
  -- end:loop

end architecture;
