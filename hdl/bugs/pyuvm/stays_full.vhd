-- Bug: the flag is cleared only when a word also enters, and a full FIFO takes none.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifo is
  generic (
    ADDR_BITS : positive := 3;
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

architecture rtl of fifo is
  constant DEPTH : positive := 2 ** ADDR_BITS;

  type mem_t is array (0 to DEPTH - 1) of std_logic_vector(WIDTH - 1 downto 0);
  signal mem : mem_t;
  signal wr_ptr, rd_ptr : unsigned(ADDR_BITS downto 0);
  signal write, read    : std_logic;
  signal full           : std_logic;
begin

  count     <= wr_ptr - rd_ptr;
  in_ready  <= not full;
  out_valid <= '1' when wr_ptr /= rd_ptr else '0';
  out_data  <= mem(to_integer(rd_ptr(ADDR_BITS - 1 downto 0)));

  write     <= in_valid and in_ready;
  read      <= out_valid and out_ready;

  process (clk)
  begin
    if rising_edge(clk) then
      if write = '1' then
        mem(to_integer(wr_ptr(ADDR_BITS - 1 downto 0))) <= in_data;
      end if;
    end if;
  end process;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        wr_ptr <= (others => '0');
        rd_ptr <= (others => '0');
        full   <= '0';
      else
        if write = '1' and read = '0' then
          full <= '1' when count = DEPTH - 1 else '0';
        elsif write = '1' then
          full <= '0';
        end if;
        if write = '1' then
          wr_ptr <= wr_ptr + 1;
        end if;
        if read = '1' then
          rd_ptr <= rd_ptr + 1;
        end if;
      end if;
    end if;
  end process;

end architecture;
