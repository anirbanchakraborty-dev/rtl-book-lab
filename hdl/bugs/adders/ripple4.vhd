library ieee;
use ieee.std_logic_1164.all;

entity ripple4 is
  port (
    a    : in  std_logic_vector(3 downto 0);
    b    : in  std_logic_vector(3 downto 0);
    cin  : in  std_logic;
    sum  : out std_logic_vector(3 downto 0);
    cout : out std_logic
  );
end entity;

architecture rtl of ripple4 is
  signal c1 : std_logic;
  signal c2 : std_logic;
  signal c3 : std_logic;
begin

  bit0 : entity work.full_adder
    port map (
      a    => a(0),
      b    => b(0),
      cin  => cin,
      sum  => sum(0),
      cout => c1
    );

  bit1 : entity work.full_adder
    port map (
      a    => a(1),
      b    => b(1),
      cin  => c1,
      sum  => sum(1),
      cout => c2
    );

  bit2 : entity work.full_adder
    port map (
      a    => a(2),
      b    => b(2),
      cin  => c1,
      sum  => sum(2),
      cout => c3
    );

  bit3 : entity work.full_adder
    port map (
      a    => a(3),
      b    => b(3),
      cin  => c3,
      sum  => sum(3),
      cout => cout
    );

end architecture;
