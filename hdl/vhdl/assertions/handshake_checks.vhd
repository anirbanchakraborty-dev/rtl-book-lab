library ieee;
use ieee.std_logic_1164.all;

-- Watches one handshake: an offer stays, with the same word, until it is taken.
entity handshake_checks is
  generic (
    WIDTH : positive := 8
  );
  port (
    clk   : in std_logic;
    rst   : in std_logic;
    valid : in std_logic;
    ready : in std_logic;
    data  : in std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of handshake_checks is
  -- listing:signals
  signal waiting : std_logic;
  signal offered : std_logic_vector(WIDTH - 1 downto 0);
  -- end:signals
begin

  -- listing:body
  process (clk)
  begin
    if rising_edge(clk) then
      waiting <= not rst and valid and not ready;
      offered <= data;
      if rst = '0' and waiting = '1' then
        assert valid = '1'
          report "the offer of " & to_hstring(offered) & " was withdrawn"
          severity error;
        assert valid = '0' or data = offered
          report "the word changed from " & to_hstring(offered) & " to " & to_hstring(data) & " while it waited"
          severity error;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
