library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity async_fifo is
  generic (
    ADDR_BITS : integer range 1 to integer'high := 3;
    WIDTH     : integer range 1 to integer'high := 8;
    STAGES    : integer range 2 to integer'high := 2
  );
  port (
    in_clk    : in  std_logic;
    in_rst    : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(WIDTH - 1 downto 0);
    out_clk   : in  std_logic;
    out_rst   : in  std_logic;
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of async_fifo is
  -- listing:source
  constant TOP_TWO : std_logic_vector(ADDR_BITS downto 0) :=
    std_logic_vector(shift_left(to_unsigned(3, ADDR_BITS + 1), ADDR_BITS - 1));

  type memory is array (0 to 2 ** ADDR_BITS - 1) of std_logic_vector(WIDTH - 1 downto 0);
  signal mem : memory;

  signal wr_ptr, rd_ptr : unsigned(ADDR_BITS downto 0);
  signal wr_gray, wr_gray_seen : std_logic_vector(ADDR_BITS downto 0);
  signal rd_gray, rd_gray_seen : std_logic_vector(ADDR_BITS downto 0);
  signal write, read : std_logic;
begin

  -- The domain of in_clk
  in_ready <= '1' when wr_gray /= (rd_gray_seen xor TOP_TWO) else '0';
  write    <= in_valid and in_ready;

  write_pointer : entity work.gray_counter
    generic map (WIDTH => ADDR_BITS + 1)
    port map (
      clk    => in_clk,
      rst    => in_rst,
      enable => write,
      bin    => wr_ptr,
      gray   => wr_gray
    );

  read_to_in : entity work.bitwise_crossing
    generic map (WIDTH => ADDR_BITS + 1, STAGES => STAGES)
    port map (
      clk => in_clk,
      rst => in_rst,
      d   => rd_gray,
      q   => rd_gray_seen
    );

  process (in_clk)
  begin
    if rising_edge(in_clk) then
      if write = '1' then
        mem(to_integer(wr_ptr(ADDR_BITS - 1 downto 0))) <= in_data;
      end if;
    end if;
  end process;
  -- end:source

  -- listing:sink
  -- The domain of out_clk
  out_valid <= '1' when rd_gray /= wr_gray_seen else '0';
  out_data  <= mem(to_integer(rd_ptr(ADDR_BITS - 1 downto 0)));
  read      <= out_valid and out_ready;

  read_pointer : entity work.gray_counter
    generic map (WIDTH => ADDR_BITS + 1)
    port map (
      clk    => out_clk,
      rst    => out_rst,
      enable => read,
      bin    => rd_ptr,
      gray   => rd_gray
    );

  write_to_out : entity work.bitwise_crossing
    generic map (WIDTH => ADDR_BITS + 1, STAGES => STAGES)
    port map (
      clk => out_clk,
      rst => out_rst,
      d   => wr_gray,
      q   => wr_gray_seen
    );
  -- end:sink

end architecture;
