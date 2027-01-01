-- The rules of one AXI4-Lite channel. CHECK true proves them, CHECK false takes them for granted.
library ieee;
use ieee.std_logic_1164.all;

-- listing:channel
entity axil_channel is
  generic (
    WIDTH : positive := 8;
    CHECK : boolean  := true
  );
  port (
    clk    : in std_logic;
    rst    : in std_logic;
    valid  : in std_logic;
    ready  : in std_logic;
    values : in std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rules of axil_channel is
  signal after_reset : std_logic := '0';
  signal was_waiting : std_logic := '0';
  signal was_values  : std_logic_vector(WIDTH - 1 downto 0);

  signal quiet_after_reset, offer_stays : boolean;

  default clock is rising_edge(clk);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      after_reset <= rst;
      was_waiting <= not rst and valid and not ready;
      was_values  <= values;
    end if;
  end process;

  quiet_after_reset <= after_reset = '0' or valid = '0';
  offer_stays       <= was_waiting = '0' or (valid = '1' and values = was_values);

  proved : if CHECK generate
    starts_quiet : assert always quiet_after_reset;
    keeps_offer  : assert always offer_stays;
  end generate;

  given : if not CHECK generate
    assume always quiet_after_reset;
    assume always offer_stays;
  end generate;

end architecture;
-- end:channel
