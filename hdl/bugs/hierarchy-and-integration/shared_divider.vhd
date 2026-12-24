library ieee;
use ieee.std_logic_1164.all;

entity shared_divider is
  generic (
    SOURCE_BITS : positive := 1;
    WIDTH       : integer range 2 to integer'high := 8;
    ADDR_BITS   : positive := 2
  );
  port (
    clk           : in  std_logic;
    rst           : in  std_logic;
    in_valid      : in  std_logic_vector(2 ** SOURCE_BITS - 1 downto 0);
    in_ready      : out std_logic_vector(2 ** SOURCE_BITS - 1 downto 0);
    in_a          : in  std_logic_vector(2 ** SOURCE_BITS * WIDTH - 1 downto 0);
    in_b          : in  std_logic_vector(2 ** SOURCE_BITS * WIDTH - 1 downto 0);
    out_valid     : out std_logic;
    out_ready     : in  std_logic;
    out_source    : out std_logic_vector(SOURCE_BITS - 1 downto 0);
    out_quotient  : out std_logic_vector(WIDTH - 1 downto 0);
    out_remainder : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of shared_divider is
  constant SOURCES : positive := 2 ** SOURCE_BITS;
  constant REQUEST_WIDTH : positive := 2 * WIDTH;
  constant ANSWER_WIDTH : positive := SOURCE_BITS + 2 * WIDTH;

  signal requests : std_logic_vector(SOURCES * REQUEST_WIDTH - 1 downto 0);
  signal request_valid, request_ready : std_logic;
  signal request : std_logic_vector(REQUEST_WIDTH - 1 downto 0);
  signal request_source, source : std_logic_vector(SOURCE_BITS - 1 downto 0);
  signal answer_valid, answer_ready : std_logic;
  signal quotient, remainder : std_logic_vector(WIDTH - 1 downto 0);
  signal answer, out_data : std_logic_vector(ANSWER_WIDTH - 1 downto 0);
begin

  -- listing:requests
  g_join : for i in 0 to SOURCES - 1 generate
    requests((i + 1) * REQUEST_WIDTH - 1 downto i * REQUEST_WIDTH) <=
      in_a((i + 1) * WIDTH - 1 downto i * WIDTH) & in_b((i + 1) * WIDTH - 1 downto i * WIDTH);
  end generate;

  choose : entity work.stream_arbiter
    generic map (
      SOURCE_BITS => SOURCE_BITS,
      WIDTH       => REQUEST_WIDTH
    )
    port map (
      clk        => clk,
      rst        => rst,
      in_valid   => in_valid,
      in_ready   => in_ready,
      in_data    => requests,
      out_valid  => request_valid,
      out_ready  => request_ready,
      out_data   => request,
      out_source => request_source
    );
  -- end:requests

  -- listing:divide
  divide : entity work.serial_divider
    generic map (WIDTH => WIDTH)
    port map (
      clk           => clk,
      rst           => rst,
      in_valid      => request_valid,
      in_ready      => request_ready,
      in_a          => request(REQUEST_WIDTH - 1 downto WIDTH),
      in_b          => request(WIDTH - 1 downto 0),
      out_valid     => answer_valid,
      out_ready     => answer_ready,
      out_quotient  => quotient,
      out_remainder => remainder
    );

  process (clk)
  begin
    if rising_edge(clk) then
      if request_valid = '1' and request_ready = '1' then
        source <= request_source;
      end if;
    end if;
  end process;
  -- end:divide

  -- listing:queue
  answer <= request_source & quotient & remainder;

  queue : entity work.fifo
    generic map (
      ADDR_BITS => ADDR_BITS,
      WIDTH     => ANSWER_WIDTH
    )
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => answer_valid,
      in_ready  => answer_ready,
      in_data   => answer,
      out_valid => out_valid,
      out_ready => out_ready,
      out_data  => out_data,
      count     => open
    );

  out_source    <= out_data(ANSWER_WIDTH - 1 downto 2 * WIDTH);
  out_quotient  <= out_data(2 * WIDTH - 1 downto WIDTH);
  out_remainder <= out_data(WIDTH - 1 downto 0);
  -- end:queue

end architecture;
