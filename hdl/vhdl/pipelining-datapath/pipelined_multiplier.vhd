library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pipelined_multiplier is
  generic (
    WIDTH  : integer range 1 to integer'high := 8;
    STAGES : integer range 1 to integer'high := 4
  );
  port (
    clk         : in  std_logic;
    rst         : in  std_logic;
    in_valid    : in  std_logic;
    in_ready    : out std_logic;
    in_a        : in  std_logic_vector(WIDTH - 1 downto 0);
    in_b        : in  std_logic_vector(WIDTH - 1 downto 0);
    in_last     : in  std_logic;
    out_valid   : out std_logic;
    out_ready   : in  std_logic;
    out_product : out std_logic_vector(2 * WIDTH - 1 downto 0);
    out_last    : out std_logic
  );
end entity;

architecture rtl of pipelined_multiplier is

  -- listing:signals
  constant BITS : integer := WIDTH / STAGES;

  type words_t is array (STAGES downto 0) of unsigned(WIDTH - 1 downto 0);

  signal valid, last : std_logic_vector(STAGES downto 0);
  signal a, high, low : words_t;
  signal product : unsigned(2 * WIDTH - 1 downto 0);
  signal advance : std_logic;

begin

  advance  <= not out_valid or out_ready;
  in_ready <= advance;

  valid(0) <= in_valid;
  last(0)  <= in_last;
  a(0)     <= unsigned(in_a);
  high(0)  <= (others => '0');
  low(0)   <= unsigned(in_b);
  -- end:signals

  assert WIDTH mod STAGES = 0 report "STAGES must divide WIDTH" severity failure;

  -- listing:stages
  stage : for i in 0 to STAGES - 1 generate
    signal sum : unsigned(WIDTH + BITS - 1 downto 0);
    signal both : unsigned(2 * WIDTH + BITS - 1 downto 0);
  begin
    sum  <= high(i) + a(i) * low(i)(BITS - 1 downto 0);
    both <= sum & low(i);

    process (clk)
    begin
      if rising_edge(clk) then
        if rst = '1' then
          valid(i + 1) <= '0';
        elsif advance = '1' then
          valid(i + 1) <= valid(i);
        end if;
        if advance = '1' then
          last(i + 1) <= last(i);
          a(i + 1)    <= a(i);
          high(i + 1) <= both(2 * WIDTH + BITS - 1 downto WIDTH + BITS);
          low(i + 1)  <= both(WIDTH + BITS - 1 downto BITS);
        end if;
      end if;
    end process;
  end generate;
  -- end:stages

  -- listing:outputs
  out_valid   <= valid(STAGES);
  out_last    <= last(STAGES);
  product     <= high(STAGES) & low(STAGES);
  out_product <= std_logic_vector(product);
  -- end:outputs

end architecture;
