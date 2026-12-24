library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity shift8_stages is
  port (
    data       : in  std_logic_vector(7 downto 0);
    amount     : in  std_logic_vector(2 downto 0);
    right      : in  std_logic;
    arithmetic : in  std_logic;
    result     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of shift8_stages is
  signal fill                 : std_logic;
  signal start, by1, by2, by4 : std_logic_vector(7 downto 0);
begin

  fill <= right and arithmetic and data(7);

  -- A left shift is a right shift of the reversed bits.
  process (all)
  begin
    for i in 0 to 7 loop
      start(i) <= data(i) when right = '1' else data(7 - i);
    end loop;
  end process;

  by1 <= fill & start(7 downto 1) when amount(0) = '1' else start;
  by2 <= (1 downto 0 => fill) & by1(7 downto 2) when amount(1) = '1' else by1;
  by4 <= (3 downto 0 => fill) & by2(7 downto 4) when amount(2) = '1' else by2;

  process (all)
  begin
    for i in 0 to 7 loop
      result(i) <= by4(i) when right = '1' else by4(7 - i);
    end loop;
  end process;

end architecture;
