library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifo_checked is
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

architecture rtl of fifo_checked is
  constant DEPTH : positive := 2 ** ADDR_BITS;

  -- listing:signals
  type mem_t is array (0 to DEPTH - 1) of std_logic_vector(WIDTH - 1 downto 0);
  signal mem : mem_t;
  signal wr_ptr, rd_ptr : unsigned(ADDR_BITS - 1 downto 0);
  signal write, read    : std_logic;
  signal apart          : unsigned(ADDR_BITS - 1 downto 0);
  -- end:signals
begin

  -- listing:body
  in_ready  <= '1' when count /= DEPTH else '0';
  out_valid <= '1' when count /= 0 else '0';
  out_data  <= mem(to_integer(rd_ptr));

  write     <= in_valid and in_ready;
  read      <= out_valid and out_ready;

  process (clk)
  begin
    if rising_edge(clk) then
      if write = '1' then
        mem(to_integer(wr_ptr)) <= in_data;
      end if;
    end if;
  end process;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        wr_ptr <= (others => '0');
        rd_ptr <= (others => '0');
        count  <= (others => '0');
      else
        if write = '1' then
          wr_ptr <= wr_ptr + 1;
        end if;
        -- The planted fault: the pointer moves even when nothing is there to read.
        -- listing:fault
        if out_ready = '1' then
          rd_ptr <= rd_ptr + 1;
        end if;
        -- end:fault
        if write = '1' and read = '0' then
          count <= count + 1;
        elsif read = '1' and write = '0' then
          count <= count - 1;
        end if;
      end if;
    end if;
  end process;
  -- end:body

  -- listing:checks
  apart <= wr_ptr - rd_ptr;

  process (clk)
  begin
    if rising_edge(clk) and rst = '0' then
      assert count <= DEPTH
        report "count is " & to_string(to_integer(count)) & " in a design for " & to_string(DEPTH) & " words"
        severity error;
      assert count(ADDR_BITS - 1 downto 0) = apart
        report "count is " & to_string(to_integer(count)) & " and the pointers are " &
               to_string(to_integer(apart)) & " apart"
        severity error;
    end if;
  end process;
  -- end:checks

end architecture;
