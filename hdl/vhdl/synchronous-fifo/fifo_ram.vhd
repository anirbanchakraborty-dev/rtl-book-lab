library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifo_ram is
  generic (
    ADDR_BITS : positive := 8;
    WIDTH     : positive := 8
  );
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(WIDTH - 1 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(WIDTH - 1 downto 0);
    count     : out unsigned(ADDR_BITS downto 0)
  );
end entity;

architecture rtl of fifo_ram is
  constant DEPTH : positive := 2 ** ADDR_BITS;

  -- listing:signals
  type mem_t is array (0 to DEPTH - 1) of std_logic_vector(WIDTH - 1 downto 0);
  signal mem : mem_t;
  signal wr_ptr, rd_ptr, waiting : unsigned(ADDR_BITS downto 0);
  signal write, fetch            : std_logic;
  -- end:signals
begin

  -- listing:body
  waiting  <= wr_ptr - rd_ptr;
  in_ready <= not waiting(ADDR_BITS);
  write    <= in_valid and in_ready;
  fetch    <= '1' when waiting /= 0 and (out_valid = '0' or out_ready = '1') else '0';
  count    <= waiting + 1 when out_valid = '1' else waiting;

  process (clk)
  begin
    if rising_edge(clk) then
      if write = '1' then
        mem(to_integer(wr_ptr(ADDR_BITS - 1 downto 0))) <= in_data;
      end if;
      if fetch = '1' then
        out_data <= mem(to_integer(rd_ptr(ADDR_BITS - 1 downto 0)));
      end if;
    end if;
  end process;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        wr_ptr    <= (others => '0');
        rd_ptr    <= (others => '0');
        out_valid <= '0';
      else
        if write = '1' then
          wr_ptr <= wr_ptr + 1;
        end if;
        if fetch = '1' then
          rd_ptr    <= rd_ptr + 1;
          out_valid <= '1';
        elsif out_ready = '1' then
          out_valid <= '0';
        end if;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
