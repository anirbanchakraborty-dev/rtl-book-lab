-- The synchronous FIFO under UVVM: two verification components, and one process that gives them their orders.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
library uvvm_util;
context uvvm_util.uvvm_util_context;
library uvvm_vvc_framework;
use uvvm_vvc_framework.ti_vvc_framework_support_pkg.all;
library bitvis_vip_axistream;
context bitvis_vip_axistream.vvc_context;

entity uvvm_bench is
  generic (SEED : positive := 7; PACKETS : natural := 40);
end entity;

architecture test of uvvm_bench is
  constant PERIOD : time     := 10 ns;
  constant DEPTH  : positive := 8;

  subtype byte_stream is t_axistream_if(
    tdata(7 downto 0), tkeep(0 downto 0), tuser(0 downto 0), tstrb(0 downto 0), tid(0 downto 0), tdest(0 downto 0));
  signal source, sink : byte_stream;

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

  -- listing:components
  engine : entity uvvm_vvc_framework.ti_uvvm_engine;

  sender : entity bitvis_vip_axistream.axistream_vvc
    generic map (GC_VVC_IS_MASTER => true, GC_DATA_WIDTH => 8, GC_INSTANCE_IDX => 1)
    port map (clk => clk, axistream_vvc_if => source);

  receiver : entity bitvis_vip_axistream.axistream_vvc
    generic map (GC_VVC_IS_MASTER => false, GC_DATA_WIDTH => 8, GC_INSTANCE_IDX => 2)
    port map (clk => clk, axistream_vvc_if => sink);
  -- end:components

  -- listing:flags
  flags : process (clk)
    variable level : natural := 0;
  begin
    if rising_edge(clk) and rst = '0' then
      if source.tvalid and source.tready then
        level := level + 1;
      end if;
      if sink.tvalid and sink.tready then
        level := level - 1;
      end if;
    elsif falling_edge(clk) and rst = '0' then
      check_value(source.tready = '1', level < DEPTH, ERROR, "in_ready with " & to_string(level) & " words inside",
                  "flags", ID_NEVER);
      check_value(sink.tvalid = '1', level > 0, ERROR, "out_valid with " & to_string(level) & " words inside",
                  "flags", ID_NEVER);
    end if;
  end process;
  -- end:flags

  director : process
    variable random : t_rand;

    -- listing:packet
    procedure packet(length : positive; note : string) is
      variable data : t_slv_array(1 to length)(7 downto 0);
    begin
      for i in data'range loop
        data(i) := random.rand(8);
      end loop;
      axistream_transmit(AXISTREAM_VVCT, 1, data, "send " & note);
      axistream_expect(AXISTREAM_VVCT, 2, data, "expect " & note);
    end procedure;
    -- end:packet
  begin
    -- listing:start
    random.set_rand_seeds(SEED, 1);
    await_uvvm_initialization(VOID);
    disable_log_msg(ALL_MESSAGES);
    enable_log_msg(ID_LOG_HDR);
    disable_log_msg(AXISTREAM_VVCT, 1, ALL_MESSAGES);
    disable_log_msg(AXISTREAM_VVCT, 2, ALL_MESSAGES);
    shared_axistream_vvc_config(2).unwanted_transaction_checking_enabled := false;
    wait until rst = '0';
    shared_axistream_vvc_config(2).unwanted_transaction_checking_enabled := true;
    -- end:start

    -- listing:test
    log(ID_LOG_HDR, "Fill the FIFO while the receiver waits");
    insert_delay(AXISTREAM_VVCT, 2, 20 * PERIOD, "let the FIFO fill up");
    packet(DEPTH + 4, "a packet longer than the FIFO");
    await_completion(AXISTREAM_VVCT, 2, 100 * PERIOD, "the words of the full FIFO");

    log(ID_LOG_HDR, "Both sides without a pause");
    packet(6 * DEPTH, "a long streak");
    await_completion(AXISTREAM_VVCT, 2, 100 * PERIOD, "the long streak");

    log(ID_LOG_HDR, "Pauses at random on both sides");
    shared_axistream_vvc_config(1).bfm_config.valid_low_at_word_num := C_MULTIPLE_RANDOM;
    shared_axistream_vvc_config(1).bfm_config.valid_low_duration    := C_RANDOM;
    shared_axistream_vvc_config(2).bfm_config.ready_low_at_word_num := C_MULTIPLE_RANDOM;
    shared_axistream_vvc_config(2).bfm_config.ready_low_duration    := C_RANDOM;
    for i in 1 to PACKETS loop
      insert_delay(AXISTREAM_VVCT, 2, random.rand(0, 12) * PERIOD, "wait between packets");
      packet(random.rand(1, 20), "packet " & to_string(i));
    end loop;
    await_completion(AXISTREAM_VVCT, 2, 100 us, "the last packet");
    -- end:test

    -- listing:finish
    report_alert_counters(FINAL);
    finish;
    -- end:finish
  end process;
end architecture;
