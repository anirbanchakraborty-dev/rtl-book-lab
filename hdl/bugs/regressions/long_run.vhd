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
  -- listing:fault
  signal above, last, allowed, later, first : unsigned(N - 1 downto 0);
  signal winner                             : unsigned(N - 1 downto 0);
  signal streak                             : unsigned(3 downto 0);
begin

  -- The planted fault: after 16 words in a row an input is left out. If it asks alone, there is
  -- no grant, and the arbiter sends a word of 0 that no input has sent.
  allowed <= unsigned(req) and not last when streak = 15 else unsigned(req);

  -- Lines above the last winner come first. If none of them asks, all may.
  later  <= allowed and above;
  first  <= later when later /= 0 else allowed;
  winner <= first and (not first + 1);
  grant  <= std_logic_vector(winner);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        above  <= (others => '0');
        last   <= (others => '0');
        streak <= (others => '0');
      elsif accept = '1' and unsigned(req) /= 0 then
        above <= not (winner or (winner - 1));
        last  <= winner;
        if winner = last then
          streak <= streak + 1;
        else
          streak <= (others => '0');
        end if;
      end if;
    end if;
  end process;
  -- end:fault

end architecture;
