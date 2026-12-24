library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
  port (
    a    : in  std_logic;
    b    : in  std_logic;
    cin  : in  std_logic;
    sum  : out std_logic;
    cout : out std_logic
  );
end entity;

architecture rtl of full_adder is
  signal partial  : std_logic;
  signal carry_ab : std_logic;
  signal carry_in : std_logic;
begin

  first : entity work.half_adder
    port map (
      a     => a,
      b     => b,
      sum   => partial,
      carry => carry_ab
    );

  second : entity work.half_adder
    port map (
      a     => partial,
      b     => cin,
      sum   => sum,
      carry => carry_in
    );

  cout <= carry_ab and carry_in;

end architecture;
