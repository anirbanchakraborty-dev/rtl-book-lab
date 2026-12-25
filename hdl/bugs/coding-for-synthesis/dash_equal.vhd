library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The number of bytes in a UTF-8 character, read from its first byte.
entity utf8_length is
  port (
    data   : in  std_logic_vector(7 downto 0);
    length : out unsigned(2 downto 0)
  );
end entity;

architecture rtl of utf8_length is
begin

  -- listing:equal
  length <= to_unsigned(1, 3) when data = "0-------" else
            to_unsigned(2, 3) when data = "110-----" else
            to_unsigned(3, 3) when data = "1110----" else
            to_unsigned(4, 3) when data = "11110---" else
            to_unsigned(0, 3);
  -- end:equal

end architecture;
