library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity addsub8 is
  port (
    a        : in  std_logic_vector(7 downto 0);
    b        : in  std_logic_vector(7 downto 0);
    subtract : in  std_logic;
    result   : out std_logic_vector(7 downto 0);
    carry    : out std_logic;
    overflow : out std_logic
  );
end entity;

architecture rtl of addsub8 is
  signal operand : std_logic_vector(7 downto 0);
  signal total   : unsigned(8 downto 0);
begin

  operand  <= not b when subtract = '1' else b;
  total    <= ('0' & unsigned(a)) + ('0' & unsigned(operand)) + subtract;
  result   <= std_logic_vector(total(7 downto 0));
  carry    <= total(8);
  overflow <= '1' when a(7) = operand(7) and total(7) /= a(7) else '0';

end architecture;
