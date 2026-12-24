library ieee;
use ieee.std_logic_1164.all;

entity adder_n is
  generic (
    WIDTH : positive := 8
  );
  port (
    a    : in  std_logic_vector(WIDTH - 1 downto 0);
    b    : in  std_logic_vector(WIDTH - 1 downto 0);
    cin  : in  std_logic;
    sum  : out std_logic_vector(WIDTH - 1 downto 0);
    cout : out std_logic
  );
end entity;

architecture rtl of adder_n is
  signal carry : std_logic_vector(WIDTH downto 0);
begin

  carry(0) <= cin;

  g_bit : for i in 0 to WIDTH - 1 generate
    add : entity work.full_adder
      port map (
        a    => a(i),
        b    => b(i),
        cin  => carry(0),  -- fault: every bit is given the first carry
        sum  => sum(i),
        cout => carry(i + 1)
      );
  end generate;

  cout <= carry(WIDTH);

end architecture;
