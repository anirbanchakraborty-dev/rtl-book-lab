-- An asynchronous FIFO that can be emptied from the side of the source.
library ieee;
use ieee.std_logic_1164.all;

entity clearable_fifo is
  generic (
    ADDR_BITS : integer range 1 to integer'high := 3;
    WIDTH     : integer range 1 to integer'high := 8
  );
  port (
    in_clk    : in  std_logic;
    in_rst    : in  std_logic;
    clear     : in  std_logic;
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

architecture rtl of clearable_fifo is
  -- listing:clear
  signal ask, asked, answered   : std_logic;
  signal fifo_ready, fifo_valid : std_logic;
  signal write, read            : std_logic;
  signal in_clear, out_clear    : std_logic;
begin

  -- The domain of in_clk
  process (in_clk)
  begin
    if rising_edge(in_clk) then
      if in_rst = '1' then
        ask <= '0';
      elsif ask = '1' then
        ask <= not answered;
      else
        ask <= clear and not answered;
      end if;
    end if;
  end process;

  in_ready <= fifo_ready and not ask and not answered;
  write    <= in_valid and in_ready;
  in_clear <= in_rst or answered;

  question : entity work.synchronizer
    port map (clk => out_clk, rst => out_rst, d => ask, q => asked);

  answer : entity work.synchronizer
    port map (clk => in_clk, rst => in_rst, d => asked, q => answered);

  -- The domain of out_clk
  out_valid <= fifo_valid and not asked;
  read      <= out_ready and out_valid;
  out_clear <= out_rst or asked;

  words : entity work.async_fifo
    generic map (
      ADDR_BITS => ADDR_BITS,
      WIDTH     => WIDTH
    )
    port map (
      in_clk    => in_clk,
      in_rst    => in_clear,
      in_valid  => write,
      in_ready  => fifo_ready,
      in_data   => in_data,
      out_clk   => out_clk,
      out_rst   => out_clear,
      out_valid => fifo_valid,
      out_ready => read,
      out_data  => out_data
    );
  -- end:clear

end architecture;
