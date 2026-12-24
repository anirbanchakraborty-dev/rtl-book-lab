library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity multiply_accumulate is
  generic (
    WIDTH     : integer range 1 to integer'high := 8;
    STAGES    : integer range 1 to integer'high := 4;
    SUM_WIDTH : integer range 1 to integer'high := 20
  );
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_a      : in  std_logic_vector(WIDTH - 1 downto 0);
    in_b      : in  std_logic_vector(WIDTH - 1 downto 0);
    in_last   : in  std_logic;
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_sum   : out std_logic_vector(SUM_WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of multiply_accumulate is
  signal product_valid, product_ready, product_last : std_logic;
  signal product : std_logic_vector(2 * WIDTH - 1 downto 0);
  signal first, take : std_logic;
  signal so_far, sum, late : unsigned(SUM_WIDTH - 1 downto 0);
begin

  multiplier : entity work.pipelined_multiplier
    generic map (
      WIDTH  => WIDTH,
      STAGES => STAGES
    )
    port map (
      clk         => clk,
      rst         => rst,
      in_valid    => in_valid,
      in_ready    => in_ready,
      in_a        => in_a,
      in_b        => in_b,
      in_last     => in_last,
      out_valid   => product_valid,
      out_ready   => product_ready,
      out_product => product,
      out_last    => product_last
    );

  -- listing:accumulate
  product_ready <= not out_valid or out_ready;
  take          <= product_valid and product_ready;
  so_far        <= (others => '0') when first = '1' else late;
  sum           <= so_far + resize(unsigned(product), SUM_WIDTH);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        first     <= '1';
        out_valid <= '0';
      elsif product_ready = '1' then
        out_valid <= take and product_last;
        if take = '1' then
          first <= product_last;
        end if;
      end if;
      if take = '1' then
        late    <= unsigned(out_sum); -- the fault
        out_sum <= std_logic_vector(sum);
      end if;
    end if;
  end process;
  -- end:accumulate

end architecture;
