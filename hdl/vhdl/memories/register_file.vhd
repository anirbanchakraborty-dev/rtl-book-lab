library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity register_file is
  generic (
    ADDR_BITS : positive := 3;
    WIDTH     : positive := 8
  );
  port (
    clk     : in  std_logic;
    we      : in  std_logic;
    waddr   : in  std_logic_vector(ADDR_BITS - 1 downto 0);
    wdata   : in  std_logic_vector(WIDTH - 1 downto 0);
    raddr_a : in  std_logic_vector(ADDR_BITS - 1 downto 0);
    raddr_b : in  std_logic_vector(ADDR_BITS - 1 downto 0);
    rdata_a : out std_logic_vector(WIDTH - 1 downto 0);
    rdata_b : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of register_file is
  -- listing:type
  type mem_t is array (0 to 2 ** ADDR_BITS - 1) of std_logic_vector(WIDTH - 1 downto 0);
  signal mem : mem_t;
  -- end:type
begin

  -- listing:body
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        mem(to_integer(unsigned(waddr))) <= wdata;
      end if;
    end if;
  end process;

  rdata_a <= mem(to_integer(unsigned(raddr_a)));
  rdata_b <= mem(to_integer(unsigned(raddr_b)));
  -- end:body

end architecture;
