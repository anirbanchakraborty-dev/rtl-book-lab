library ieee;
use ieee.std_logic_1164.all;

-- The second register stores at every second edge of the one clock.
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
  signal phase : std_logic;
  signal first : std_logic_vector(7 downto 0);
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        phase <= '0';
      else
        phase <= not phase;
      end if;
      first <= d;
      if phase = '0' then
        q <= first;
      end if;
    end if;
  end process;
  -- end:body
end architecture;
