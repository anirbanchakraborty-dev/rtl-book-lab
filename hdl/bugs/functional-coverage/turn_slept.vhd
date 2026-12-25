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
  signal above, later, first : unsigned(N - 1 downto 0);
  signal winner              : unsigned(N - 1 downto 0);
  signal quiet               : unsigned(2 downto 0);
begin

  -- Lines above the last winner come first. If none of them asks, all may.
  later  <= unsigned(req) and above;
  first  <= later when later /= 0 else unsigned(req);
  winner <= first and (not first + 1);
  grant  <= std_logic_vector(winner);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        above <= (others => '0');
        quiet <= (others => '0');
      elsif unsigned(req) = 0 then
        -- The planted fault: the eighth clock without a request puts the arbiter to sleep, and it forgets the turn.
        if quiet = 7 then
          above <= (others => '0');
        else
          quiet <= quiet + 1;
        end if;
      else
        quiet <= (others => '0');
        if accept = '1' then
          above <= not (winner or (winner - 1));
        end if;
      end if;
    end if;
  end process;

end architecture;
