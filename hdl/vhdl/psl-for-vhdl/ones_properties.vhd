library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The rules of serial_ones in PSL. Every port is an input.
entity ones_properties is
  port (
    clk       : in std_logic;
    rst       : in std_logic;
    in_valid  : in std_logic;
    in_ready  : in std_logic;
    in_data   : in std_logic_vector(7 downto 0);
    out_valid : in std_logic;
    out_ready : in std_logic;
    out_data  : in std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of ones_properties is
  -- listing:clock
  default clock is rising_edge(clk);
  -- end:clock

  -- listing:signals
  signal accept  : std_logic;
  signal waiting : std_logic;
  signal offered : std_logic_vector(3 downto 0);
  signal word    : std_logic_vector(7 downto 0);
  signal taken   : std_logic_vector(1 to 8);
  -- end:signals

  function ones_of(value : std_logic_vector) return natural is
    variable total : natural := 0;
  begin
    for i in value'range loop
      if value(i) = '1' then
        total := total + 1;
      end if;
    end loop;
    return total;
  end function;
begin

  -- listing:names
  accept  <= in_valid and in_ready;
  waiting <= out_valid and not out_ready;
  -- end:names

  -- listing:stands
  offer_stands : assert always ((waiting -> next (out_valid)) abort rst)
    report "the offer was withdrawn";
  -- end:stands

  -- listing:memory
  remember : process (clk)
  begin
    if rising_edge(clk) then
      offered <= out_data;
      if accept then
        word <= in_data;
      end if;
      taken <= accept & taken(1 to 7);
      if rst then
        taken <= (others => '0');
      end if;
    end if;
  end process;
  -- end:memory

  -- listing:values
  result_stands : assert always ((waiting -> next (out_data = offered)) abort rst)
    report "the result changed while it waited";

  counts_ones : assert always ((accept -> next[9] (unsigned(out_data) = ones_of(word))) abort rst)
    report "the result is not the number of ones";
  -- end:values

  -- listing:eight
  takes_eight : assert always ((accept -> next[9] (out_valid)) abort rst)
    report "the result did not come after eight clocks";

  not_early : assert never (out_valid and (or taken))
    report "the result came too early";
  -- end:eight

  -- listing:closed
  closes : assert always ((accept -> next (not in_ready)) abort rst)
    report "ready stayed high after a word";

  stays_closed : assert always (((not in_ready and not out_valid) -> next (not in_ready)) abort rst)
    report "ready came back too soon";
  -- end:closed

end architecture;
