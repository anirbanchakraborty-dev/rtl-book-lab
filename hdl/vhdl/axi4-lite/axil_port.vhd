-- One AXI4-Lite port: gathers a write from two channels and shares the registers with the reads.
library ieee;
use ieee.std_logic_1164.all;

entity axil_port is
  port (
    clk     : in  std_logic;
    rst     : in  std_logic;
    awvalid : in  std_logic;
    awready : out std_logic;
    awaddr  : in  std_logic_vector(7 downto 0);
    wvalid  : in  std_logic;
    wready  : out std_logic;
    wdata   : in  std_logic_vector(31 downto 0);
    wstrb   : in  std_logic_vector(3 downto 0);
    bvalid  : out std_logic;
    bready  : in  std_logic;
    bresp   : out std_logic_vector(1 downto 0);
    arvalid : in  std_logic;
    arready : out std_logic;
    araddr  : in  std_logic_vector(7 downto 0);
    rvalid  : out std_logic;
    rready  : in  std_logic;
    rdata   : out std_logic_vector(31 downto 0);
    rresp   : out std_logic_vector(1 downto 0);
    -- the registers
    writing : out std_logic;
    write   : out std_logic;
    address : out std_logic_vector(7 downto 0);
    data    : out std_logic_vector(31 downto 0);
    strobe  : out std_logic_vector(3 downto 0);
    value   : in  std_logic_vector(31 downto 0);
    refused : in  std_logic
  );
end entity;

architecture rtl of axil_port is
  signal have_address, have_data, have_read        : std_logic;
  signal write_address, read_address               : std_logic_vector(7 downto 0);
  signal can_write, can_read, reading : std_logic;
begin

  -- listing:gather
  awready <= not have_address;
  wready  <= not have_data;
  arready <= not have_read;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        have_address <= '0';
        have_data    <= '0';
        have_read    <= '0';
      else
        if awvalid and awready then
          have_address <= '1';
        elsif writing then
          have_address <= '0';
        end if;
        if wvalid and wready then
          have_data <= '1';
        elsif writing then
          have_data <= '0';
        end if;
        if arvalid and arready then
          have_read <= '1';
        elsif reading then
          have_read <= '0';
        end if;
      end if;
      if awvalid and awready then
        write_address <= awaddr;
      end if;
      if wvalid and wready then
        data   <= wdata;
        strobe <= wstrb;
      end if;
      if arvalid and arready then
        read_address <= araddr;
      end if;
    end if;
  end process;
  -- end:gather

  -- listing:turns
  can_write <= have_address and have_data and (not bvalid or bready);
  can_read  <= have_read and (not rvalid or rready);
  writing   <= can_write;  -- no address is held in the next cycle, so a read can't wait long
  reading   <= can_read and not can_write;
  -- end:turns

  -- listing:answers
  address <= write_address when writing = '1' else read_address;
  write   <= writing and not refused;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        bvalid <= '0';
      elsif writing then
        bvalid <= '1';
      elsif bready then
        bvalid <= '0';
      end if;
      if writing then
        bresp <= refused & '0';
      end if;

      if rst = '1' then
        rvalid <= '0';
      elsif reading then
        rvalid <= '1';
      elsif rready then
        rvalid <= '0';
      end if;
      if reading then
        rresp <= refused & '0';
        rdata <= value;
      end if;
    end if;
  end process;
  -- end:answers

end architecture;
