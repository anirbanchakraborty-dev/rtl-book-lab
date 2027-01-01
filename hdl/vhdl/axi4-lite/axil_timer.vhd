-- The timer behind AXI4-Lite. The registers and the counter are those of the APB timer, unchanged.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity axil_timer is
  port (
    aclk    : in  std_logic;
    aresetn : in  std_logic;
    awvalid : in  std_logic;
    awready : out std_logic;
    awaddr  : in  std_logic_vector(7 downto 0);
    awprot  : in  std_logic_vector(2 downto 0);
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
    arprot  : in  std_logic_vector(2 downto 0);
    rvalid  : out std_logic;
    rready  : in  std_logic;
    rdata   : out std_logic_vector(31 downto 0);
    rresp   : out std_logic_vector(1 downto 0);
    irq     : out std_logic
  );
end entity;

architecture rtl of axil_timer is
  signal rst, writing, write, refused, enable, expire : std_logic;
  signal address                                      : std_logic_vector(7 downto 0);
  signal data, value                                  : std_logic_vector(31 downto 0);
  signal strobe                                       : std_logic_vector(3 downto 0);
  signal period, count                                : unsigned(15 downto 0);
begin

  rst <= not aresetn;

  -- listing:parts
  bus_side : entity work.axil_port
    port map (
      clk     => aclk,
      rst     => rst,
      awvalid => awvalid,
      awready => awready,
      awaddr  => awaddr,
      wvalid  => wvalid,
      wready  => wready,
      wdata   => wdata,
      wstrb   => wstrb,
      bvalid  => bvalid,
      bready  => bready,
      bresp   => bresp,
      arvalid => arvalid,
      arready => arready,
      araddr  => araddr,
      rvalid  => rvalid,
      rready  => rready,
      rdata   => rdata,
      rresp   => rresp,
      writing => writing,
      write   => write,
      address => address,
      data    => data,
      strobe  => strobe,
      value   => value,
      refused => refused
    );

  registers : entity work.timer_registers
    port map (
      clk     => aclk,
      rst     => rst,
      write   => write,
      address => address,
      pwrite  => writing,
      wdata   => data,
      strobe  => strobe,
      rdata   => value,
      refused => refused,
      enable  => enable,
      period  => period,
      count   => count,
      expire  => expire,
      irq     => irq
    );
  -- end:parts

  core : entity work.timer_core
    port map (
      clk    => aclk,
      rst    => rst,
      enable => enable,
      period => period,
      count  => count,
      expire => expire
    );

end architecture;
