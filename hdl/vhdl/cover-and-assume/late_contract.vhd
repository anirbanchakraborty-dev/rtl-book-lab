library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The rules of late_ones, what it assumes about the sender, and the cases that have to be possible.
entity late_contract is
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

architecture rtl of late_contract is
  default clock is rising_edge(clk);

  signal accept     : std_logic;
  signal unanswered : std_logic;
  signal waiting    : std_logic;
  signal result     : std_logic;
  signal running    : std_logic;
  signal shown      : std_logic_vector(7 downto 0);
  signal word       : std_logic_vector(7 downto 0);
  signal offered    : std_logic_vector(3 downto 0);
  signal taken      : std_logic_vector(1 to 7);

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

  accept     <= in_valid and in_ready;
  unanswered <= in_valid and not in_ready;
  waiting    <= out_valid and not out_ready;
  result     <= out_valid and out_ready;
  running    <= not rst;

  remember : process (clk)
  begin
    if rising_edge(clk) then
      shown   <= in_data;
      offered <= out_data;
      if accept then
        word <= in_data;
      end if;
      taken <= accept & taken(1 to 6);
      if rst then
        taken <= (others => '0');
      end if;
    end if;
  end process;

  -- listing:sender
  -- psl holds_valid : assume always ((unanswered -> next (in_valid)) abort rst);
  -- psl holds_data : assume always ((unanswered -> next (in_data = shown)) abort rst);
  -- end:sender

  -- listing:rules
  takes_eight  : assert always ((accept -> next[8] (out_valid)) abort rst);
  not_early    : assert never (not rst and out_valid and (or taken));
  counts_ones  : assert always ((out_valid -> (unsigned(out_data) = ones_of(word))) abort rst);
  offer_stands : assert always ((waiting -> next (out_valid and (out_data ?= offered))) abort rst);
  -- end:rules

  -- listing:cases
  sender_waits   : cover {running and unanswered};
  result_taken   : cover {running and result};
  receiver_waits : cover {running and waiting};
  all_ones       : cover {running and out_valid and (out_data ?= "1000")};
  three_results  : cover {{result[->3]} && {running[*]}};
  -- end:cases

end architecture;
