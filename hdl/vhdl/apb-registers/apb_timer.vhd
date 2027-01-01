-- A timer that a program controls over APB.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity apb_timer is
  port (
    clk     : in  std_logic;
    rst     : in  std_logic;
    psel    : in  std_logic;
    penable : in  std_logic;
    pwrite  : in  std_logic;
    paddr   : in  std_logic_vector(7 downto 0);
    pwdata  : in  std_logic_vector(31 downto 0);
    pstrb   : in  std_logic_vector(3 downto 0);
    pready  : out std_logic;
    prdata  : out std_logic_vector(31 downto 0);
    pslverr : out std_logic;
    irq     : out std_logic
  );
end entity;

architecture rtl of apb_timer is
  signal write, refused, enable, expire : std_logic;
  signal rdata                          : std_logic_vector(31 downto 0);
  signal period, count                  : unsigned(15 downto 0);
begin

  bus_side : entity work.apb_port
    port map (
      clk     => clk,
      rst     => rst,
      psel    => psel,
      penable => penable,
      pwrite  => pwrite,
      pready  => pready,
      prdata  => prdata,
      pslverr => pslverr,
      write   => write,
      read    => open,
      rdata   => rdata,
      refused => refused
    );

  registers : entity work.timer_registers
    port map (
      clk     => clk,
      rst     => rst,
      write   => write,
      address => paddr,
      pwrite  => pwrite,
      wdata   => pwdata,
      strobe  => pstrb,
      rdata   => rdata,
      refused => refused,
      enable  => enable,
      period  => period,
      count   => count,
      expire  => expire,
      irq     => irq
    );

  core : entity work.timer_core
    port map (
      clk    => clk,
      rst    => rst,
      enable => enable,
      period => period,
      count  => count,
      expire => expire
    );

end architecture;
