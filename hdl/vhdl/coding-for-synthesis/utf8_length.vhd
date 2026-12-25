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

  -- listing:case
  process (all)
  begin
    case? data is
      when "0-------" => length <= to_unsigned(1, 3);
      when "110-----" => length <= to_unsigned(2, 3);
      when "1110----" => length <= to_unsigned(3, 3);
      when "11110---" => length <= to_unsigned(4, 3);
      when others     => length <= to_unsigned(0, 3);
    end case?;
  end process;
  -- end:case

end architecture;
