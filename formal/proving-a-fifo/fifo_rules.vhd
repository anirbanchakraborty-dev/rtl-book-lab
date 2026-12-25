-- The rules of a FIFO, written only about its ports, so that they fit every design with these ports.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifo_rules is
  generic (
    ADDR_BITS : positive := 3;
    WIDTH     : positive := 8
  );
  port (
    clk       : in std_logic;
    rst       : in std_logic;
    in_valid  : in std_logic;
    in_ready  : in std_logic;
    in_data   : in std_logic_vector(WIDTH - 1 downto 0);
    out_valid : in std_logic;
    out_ready : in std_logic;
    out_data  : in std_logic_vector(WIDTH - 1 downto 0);
    count     : in unsigned(ADDR_BITS downto 0);
    choose    : in std_logic;

    -- What the checker knows, for proofs that also look inside the design.
    now_following : out std_logic;
    now_word      : out std_logic_vector(WIDTH - 1 downto 0);
    now_ahead     : out unsigned(ADDR_BITS + 1 downto 0)
  );
end entity;

architecture rules of fifo_rules is
  constant DEPTH : positive := 2 ** ADDR_BITS;

  signal entered, left : std_logic;
  signal known         : std_logic := '0';
  signal held          : unsigned(ADDR_BITS + 1 downto 0) := (others => '0');

  signal following : std_logic := '0';
  signal word      : std_logic_vector(WIDTH - 1 downto 0);
  signal ahead     : unsigned(ADDR_BITS + 1 downto 0);

  default clock is rising_edge(clk);
begin

  now_following <= following;
  now_word      <= word;
  now_ahead     <= ahead;

  -- listing:count
  entered <= in_valid and in_ready;
  left    <= out_valid and out_ready;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        known <= '0';
        held  <= (others => '0');
      else
        known <= '1' when held /= ("" & left) else '0';
        held  <= held + ("" & entered) - ("" & left);
      end if;
    end if;
  end process;

  count_is_right     : assert always rst = '1' or count = held;
  nothing_invented   : assert always rst = '1' or out_valid = '0' or held /= 0;
  takes_if_room      : assert always rst = '1' or in_ready = '1' or held >= DEPTH;
  offers_what_it_has : assert always rst = '1' or out_valid = '1' or known = '0';
  -- end:count

  -- listing:follow
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        following <= '0';
      elsif following = '0' then
        if entered = '1' and choose = '1' then
          following <= '1';
          word      <= in_data;
          ahead     <= held - ("" & left);
        end if;
      elsif left = '1' then
        if ahead = 0 then
          following <= '0';
        else
          ahead <= ahead - 1;
        end if;
      end if;
    end if;
  end process;

  still_inside : assert always rst = '1' or following = '0' or ahead < held;
  right_word   : assert always
    rst = '1' or following = '0' or out_valid = '0' or ahead /= 0 or out_data = word;
  longest_way  : cover {rst = '0' and following = '1' and ahead = DEPTH - 1};
  -- end:follow

end architecture;
