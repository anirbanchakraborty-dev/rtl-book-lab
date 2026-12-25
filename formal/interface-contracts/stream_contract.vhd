-- The contract of one valid-ready connection. The side under check has to keep its own rules,
-- and it relies on the rules of the other side.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity stream_contract is
  generic (
    WIDTH    : positive := 8;
    SOURCE   : boolean  := true;
    PATIENCE : natural range 0 to 255 := 0
  );
  port (
    clk   : in std_logic;
    rst   : in std_logic;
    valid : in std_logic;
    ready : in std_logic;
    data  : in std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rules of stream_contract is
  -- listing:rules
  signal after_reset : std_logic := '0';
  signal waiting     : std_logic := '0';
  signal offered     : std_logic_vector(WIDTH - 1 downto 0);
  signal refused     : unsigned(7 downto 0) := (others => '0');

  signal quiet_after_reset : boolean;
  signal offer_stays       : boolean;
  signal word_stays        : boolean;
  signal taken_in_time     : boolean;
  signal taken_late        : boolean;

  default clock is rising_edge(clk);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      after_reset <= rst;
      waiting     <= not rst and valid and not ready;
      offered     <= data;
      if rst = '0' and valid = '1' and ready = '0' then
        refused <= refused + 1;
      else
        refused <= (others => '0');
      end if;
    end if;
  end process;

  quiet_after_reset <= rst = '1' or after_reset = '0' or valid = '0';
  offer_stays       <= rst = '1' or waiting = '0' or valid = '1';
  word_stays        <= rst = '1' or waiting = '0' or data = offered;
  taken_in_time     <= rst = '1' or valid = '0' or ready = '1' or refused + 1 < PATIENCE;
  taken_late        <= rst = '0' and valid = '1' and ready = '1' and refused + 1 = PATIENCE;
  -- end:rules

  -- listing:sides
  source_side : if SOURCE generate
    source_is_quiet    : assert always quiet_after_reset;
    source_keeps_offer : assert always offer_stays;
    source_keeps_word  : assert always word_stays;

    with_promise : if PATIENCE > 0 generate
      assume always taken_in_time;
    end generate;
  end generate;

  sink_side : if not SOURCE generate
    assume always quiet_after_reset;
    assume always offer_stays;
    assume always word_stays;

    with_promise : if PATIENCE > 0 generate
      sink_takes_in_time : assert always taken_in_time;
      taken_at_the_limit : cover {taken_late};
    end generate;
  end generate;
  -- end:sides

end architecture;
