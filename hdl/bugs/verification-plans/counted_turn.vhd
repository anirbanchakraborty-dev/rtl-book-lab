library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity round_robin is
  generic (
    N : positive := 4
  );
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    req    : in  std_logic_vector(N - 1 downto 0);
    accept : in  std_logic;
    grant  : out std_logic_vector(N - 1 downto 0)
  );
end entity;

architecture rtl of round_robin is
  signal later, first : unsigned(N - 1 downto 0);
  signal turn         : natural range 0 to N - 1;
begin

  -- The planted fault: the turn counts the words and ignores who sent them.
  -- listing:counted
  later <= unsigned(req) and shift_left(unsigned'(N - 1 downto 0 => '1'), turn);
  first <= later when later /= 0 else unsigned(req);
  grant <= std_logic_vector(first and (not first + 1));

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        turn <= 0;
      elsif accept = '1' and unsigned(req) /= 0 then
        turn <= (turn + 1) mod N;
      end if;
    end if;
  end process;
  -- end:counted

end architecture;
