-- The synchronous FIFO served by one process that calls UVVM's bus model for both sides in turn.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
library uvvm_util;
context uvvm_util.uvvm_util_context;
library bitvis_vip_axistream;
use bitvis_vip_axistream.axistream_bfm_pkg.all;

entity bfm_demo is
  generic (WORDS : positive := 8);
end entity;

architecture test of bfm_demo is
  constant PERIOD : time := 10 ns;

  -- listing:bus
  subtype byte_stream is t_axistream_if(
    tdata(7 downto 0), tkeep(0 downto 0), tuser(0 downto 0), tstrb(0 downto 0), tid(0 downto 0), tdest(0 downto 0));
  signal source : byte_stream := init_axistream_if_signals(true, 8, 1, 1, 1);
  signal sink   : byte_stream := init_axistream_if_signals(false, 8, 1, 1, 1);
  -- end:bus

  signal clk, rst : std_logic := '1';
  signal count    : unsigned(3 downto 0);
begin
  clk <= not clk after PERIOD / 2;
  rst <= '0' after 4 * PERIOD + 1 ns;

  dut : entity work.fifo
    port map (clk => clk, rst => rst, in_valid => source.tvalid, in_ready => source.tready, in_data => source.tdata,
              out_valid => sink.tvalid, out_ready => sink.tready, out_data => sink.tdata, count => count);
  sink.tkeep <= "1";
  sink.tlast <= '0';

  -- listing:test
  process
    variable data : t_slv_array(1 to WORDS)(7 downto 0);
  begin
    for i in data'range loop
      data(i) := std_logic_vector(to_unsigned(16 * i + 1, 8));
    end loop;
    wait until rst = '0';

    axistream_transmit(data, "send the words", clk, source);
    axistream_expect(data, "get them back", clk, sink);

    report_alert_counters(FINAL);
    finish;
  end process;
  -- end:test
end architecture;
