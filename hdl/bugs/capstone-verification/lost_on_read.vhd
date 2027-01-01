-- Planted bug: a byte that arrives in the same cycle as a read is not stored, and nobody is told.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity apb_uart is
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
    irq     : out std_logic;
    tx      : out std_logic;
    rx      : in  std_logic
  );
end entity;

architecture rtl of apb_uart is
  signal write, read, refused                            : std_logic;
  signal rdata                                           : std_logic_vector(31 downto 0);
  signal divisor                                         : unsigned(15 downto 0);
  signal send_valid, send_ready, next_valid, next_ready  : std_logic;
  signal send_data, next_data, arrived_data              : std_logic_vector(7 downto 0);
  signal busy, arrived, arrived_error, arrived_ready     : std_logic;
  signal accepted                                        : std_logic;
  signal overrun, received_valid, received_ready         : std_logic;
  signal received_data                                   : std_logic_vector(8 downto 0);
  signal to_send, received                               : unsigned(4 downto 0);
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
      read    => read,
      rdata   => rdata,
      refused => refused
    );

  overrun <= arrived and not arrived_ready;
  accepted <= arrived and not (received_ready and received_valid);

  registers : entity work.uart_registers
    port map (
      clk            => clk,
      rst            => rst,
      write          => write,
      read           => read,
      address        => paddr,
      pwrite         => pwrite,
      wdata          => pwdata,
      strobe         => pstrb,
      rdata          => rdata,
      refused        => refused,
      divisor        => divisor,
      send_valid     => send_valid,
      send_ready     => send_ready,
      send_data      => send_data,
      to_send        => to_send,
      busy           => busy,
      received_valid => received_valid,
      received_ready => received_ready,
      received_data  => received_data,
      received       => received,
      overrun        => overrun,
      irq            => irq
    );

  send_queue : entity work.fifo
    generic map (ADDR_BITS => 4, WIDTH => 8)
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => send_valid,
      in_ready  => send_ready,
      in_data   => send_data,
      out_valid => next_valid,
      out_ready => next_ready,
      out_data  => next_data,
      count     => to_send
    );

  line_side : entity work.uart
    port map (
      clk       => clk,
      rst       => rst,
      divisor   => divisor,
      in_valid  => next_valid,
      in_ready  => next_ready,
      in_data   => next_data,
      busy      => busy,
      tx        => tx,
      rx        => rx,
      out_valid => arrived,
      out_data  => arrived_data,
      out_error => arrived_error
    );

  receive_queue : entity work.fifo
    generic map (ADDR_BITS => 4, WIDTH => 9)
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => accepted,
      in_ready  => arrived_ready,
      in_data   => arrived_error & arrived_data,
      out_valid => received_valid,
      out_ready => received_ready,
      out_data  => received_data,
      count     => received
    );

end architecture;
