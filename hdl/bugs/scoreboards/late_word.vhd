library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity stream_arbiter is
  generic (
    SOURCE_BITS : positive := 2;
    WIDTH       : positive := 8
  );
  port (
    clk        : in  std_logic;
    rst        : in  std_logic;
    in_valid   : in  std_logic_vector(2 ** SOURCE_BITS - 1 downto 0);
    in_ready   : out std_logic_vector(2 ** SOURCE_BITS - 1 downto 0);
    in_data    : in  std_logic_vector(2 ** SOURCE_BITS * WIDTH - 1 downto 0);
    out_valid  : out std_logic;
    out_ready  : in  std_logic;
    out_data   : out std_logic_vector(WIDTH - 1 downto 0);
    out_source : out std_logic_vector(SOURCE_BITS - 1 downto 0)
  );
end entity;

architecture rtl of stream_arbiter is
  constant N : positive := 2 ** SOURCE_BITS;
  -- listing:signals
  signal grant  : std_logic_vector(N - 1 downto 0);
  signal free   : std_logic;
  signal word   : std_logic_vector(WIDTH - 1 downto 0);
  signal source : unsigned(SOURCE_BITS - 1 downto 0);

  signal mid_valid, mid_free : std_logic;
  signal mid_data            : std_logic_vector(WIDTH - 1 downto 0);
  signal mid_source          : std_logic_vector(SOURCE_BITS - 1 downto 0);
  -- end:signals
begin

  -- listing:body
  turns : entity work.round_robin
    generic map (
      N => N
    )
    port map (
      clk    => clk,
      rst    => rst,
      req    => in_valid,
      accept => free,
      grant  => grant
    );

  mid_free <= not out_valid or out_ready;
  free     <= not mid_valid or mid_free;
  in_ready <= grant when free = '1' else (others => '0');

  -- The grant has at most one 1, which picks the word and its number.
  process (all)
  begin
    word   <= (others => '0');
    source <= (others => '0');
    for i in 0 to N - 1 loop
      if grant(i) = '1' then
        word   <= in_data((i + 1) * WIDTH - 1 downto i * WIDTH);
        source <= to_unsigned(i, SOURCE_BITS);
      end if;
    end loop;
  end process;

  -- The planted fault: every word passes one register too many.
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        mid_valid <= '0';
        out_valid <= '0';
      else
        if free = '1' then
          mid_valid <= or in_valid;
        end if;
        if mid_free = '1' then
          out_valid <= mid_valid;
        end if;
      end if;
      if free = '1' then
        mid_data   <= word;
        mid_source <= std_logic_vector(source);
      end if;
      if mid_free = '1' then
        out_data   <= mid_data;
        out_source <= mid_source;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
