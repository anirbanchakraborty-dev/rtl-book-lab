library ieee;
use ieee.std_logic_1164.all;

-- Two registers in a row. The second one uses a copy of the clock.
entity copied_clock is
  port (
    clk : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of copied_clock is
  -- listing:body
  signal copy  : std_logic;
  signal first : std_logic_vector(7 downto 0);
begin
  copy <= clk;

  process (clk)
  begin
    if rising_edge(clk) then
      first <= d;
    end if;
  end process;

  process (copy)
  begin
    if rising_edge(copy) then
      q <= first;
    end if;
  end process;
  -- end:body
end architecture;
