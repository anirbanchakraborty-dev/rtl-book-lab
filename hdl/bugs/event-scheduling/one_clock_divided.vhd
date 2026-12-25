library ieee;
use ieee.std_logic_1164.all;

-- Bug: the second register has a divided clock of its own.
entity one_clock is
  port (
    clk   : in  std_logic;
    reset : in  std_logic;
    d     : in  std_logic_vector(7 downto 0);
    q     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of one_clock is
  -- listing:body
  signal slow  : std_logic;
  signal first : std_logic_vector(7 downto 0);
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        slow <= '0';
      else
        slow <= not slow;
      end if;
      first <= d;
    end if;
  end process;

  process (slow)
  begin
    if rising_edge(slow) then
      q <= first;
    end if;
  end process;
  -- end:body
end architecture;
