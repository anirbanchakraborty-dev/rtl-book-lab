-- The rules of one APB connection. The side under check has to keep its own rules,
-- and it relies on the rules of the other side.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity apb_contract is
  generic (
    REQUESTER : boolean := false;
    LIMIT     : natural range 0 to 255 := 1
  );
  port (
    clk     : in std_logic;
    rst     : in std_logic;
    psel    : in std_logic;
    penable : in std_logic;
    pwrite  : in std_logic;
    paddr   : in std_logic_vector(7 downto 0);
    pwdata  : in std_logic_vector(31 downto 0);
    pstrb   : in std_logic_vector(3 downto 0);
    pready  : in std_logic;
    pslverr : in std_logic
  );
end entity;

architecture rules of apb_contract is
  -- listing:rules
  signal after_reset : std_logic := '0';
  signal unfinished  : std_logic := '0';
  signal waited      : unsigned(7 downto 0) := (others => '0');
  signal was_write   : std_logic;
  signal was_address : std_logic_vector(7 downto 0);
  signal was_data    : std_logic_vector(31 downto 0);
  signal was_strobe  : std_logic_vector(3 downto 0);

  signal quiet_after_reset, enable_second, select_stays : boolean;
  signal request_stays, data_stays, read_without_strobe : boolean;
  signal ends_in_time, error_at_the_end                 : boolean;

  default clock is rising_edge(clk);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      after_reset <= rst;
      unfinished  <= not rst and psel and not (penable and pready);
      was_write   <= pwrite;
      was_address <= paddr;
      was_data    <= pwdata;
      was_strobe  <= pstrb;
      if rst = '0' and psel = '1' and penable = '1' and pready = '0' then
        waited <= waited + 1;
      else
        waited <= (others => '0');
      end if;
    end if;
  end process;

  quiet_after_reset   <= after_reset = '0' or psel = '0';
  enable_second       <= rst = '1' or psel = '0' or penable = unfinished;
  select_stays        <= rst = '1' or unfinished = '0' or psel = '1';
  request_stays       <= rst = '1' or unfinished = '0'
                         or (pwrite = was_write and paddr = was_address and pstrb = was_strobe);
  data_stays          <= rst = '1' or unfinished = '0' or pwrite = '0' or pwdata = was_data;
  read_without_strobe <= rst = '1' or psel = '0' or pwrite = '1' or pstrb = "0000";

  ends_in_time        <= rst = '1' or psel = '0' or penable = '0' or pready = '1' or waited < LIMIT;
  error_at_the_end    <= rst = '1' or pslverr = '0' or (psel = '1' and penable = '1' and pready = '1');
  -- end:rules

  -- listing:sides
  requester_side : if REQUESTER generate
    starts_quiet    : assert always quiet_after_reset;
    enables_second  : assert always enable_second;
    keeps_select    : assert always select_stays;
    keeps_request   : assert always request_stays;
    keeps_data      : assert always data_stays;
    reads_no_strobe : assert always read_without_strobe;
    assume always ends_in_time;
    assume always error_at_the_end;
  end generate;

  completer_side : if not REQUESTER generate
    assume always quiet_after_reset;
    assume always enable_second;
    assume always select_stays;
    assume always request_stays;
    assume always data_stays;
    assume always read_without_strobe;
    answers_in_time : assert always ends_in_time;
    errs_at_the_end : assert always error_at_the_end;
  end generate;
  -- end:sides

end architecture;
