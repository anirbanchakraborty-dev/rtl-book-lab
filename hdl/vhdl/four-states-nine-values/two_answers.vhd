library ieee;
use ieee.std_logic_1164.all;

-- Two outputs meet on eight lines. Each of them can let go of the lines.
entity two_answers is
  port (
    drive  : in  std_logic_vector(1 downto 0);
    first  : in  std_logic_vector(7 downto 0);
    second : in  std_logic_vector(7 downto 0);
    line   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture sim of two_answers is
begin

  -- listing:body
  line <= first when drive(0) = '1' else (others => 'Z');
  line <= second when drive(1) = '1' else (others => 'Z');
  -- end:body

end architecture;
