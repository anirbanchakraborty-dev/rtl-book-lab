-- A transmitter and a receiver that share their ticks.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    divisor   : in  unsigned(15 downto 0);
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(7 downto 0);
    busy      : out std_logic;
    tx        : out std_logic;
    rx        : in  std_logic;
    out_valid : out std_logic;
    out_data  : out std_logic_vector(7 downto 0);
    out_error : out std_logic
  );
end entity;

architecture rtl of uart is
  signal tick : std_logic;
begin

  ticks : entity work.uart_ticks
    port map (clk => clk, rst => rst, divisor => divisor, tick => tick);

  transmitter : entity work.uart_tx
    port map (
      clk      => clk,
      rst      => rst,
      tick     => tick,
      in_valid => in_valid,
      in_ready => in_ready,
      in_data  => in_data,
      busy     => busy,
      tx       => tx
    );

  receiver : entity work.uart_rx
    port map (
      clk       => clk,
      rst       => rst,
      tick      => tick,
      rx        => rx,
      out_valid => out_valid,
      out_data  => out_data,
      out_error => out_error
    );

end architecture;
