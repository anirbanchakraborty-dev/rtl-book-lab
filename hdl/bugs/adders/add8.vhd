library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity add8 is
  port (
    a        : in  std_logic_vector(7 downto 0);
    b        : in  std_logic_vector(7 downto 0);
    cin      : in  std_logic;
    sum      : out std_logic_vector(7 downto 0);
    cout     : out std_logic;
    overflow : out std_logic
  );
end entity;

architecture rtl of add8 is
  signal total : unsigned(7 downto 0);
begin

  total    <= unsigned(a) + unsigned(b) + cin;
  sum      <= std_logic_vector(total);
  cout     <= '1' when total < unsigned(a) else '0';
  overflow <= '1' when a(7) = b(7) and total(7) /= a(7) else '0';

end architecture;
