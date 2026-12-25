-- One of the three FIFOs with the rules at its ports. DESIGN says which one.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifo_proof is
  generic (
    DESIGN    : natural  := 0;
    ADDR_BITS : positive := 2;
    WIDTH     : positive := 8
  );
  port (
    clk       : in std_logic;
    rst       : in std_logic;
    in_valid  : in std_logic;
    in_data   : in std_logic_vector(WIDTH - 1 downto 0);
    out_ready : in std_logic;
    choose    : in std_logic
  );
end entity;

architecture proof of fifo_proof is
  signal in_ready  : std_logic;
  signal out_valid : std_logic;
  signal out_data  : std_logic_vector(WIDTH - 1 downto 0);
  signal count     : unsigned(ADDR_BITS downto 0);
  signal started   : std_logic := '0';

  default clock is rising_edge(clk);
begin

  -- listing:designs
  with_design : case DESIGN generate
    when 0 =>
      dut : entity work.fifo
        generic map (ADDR_BITS => ADDR_BITS, WIDTH => WIDTH)
        port map (
          clk => clk, rst => rst,
          in_valid => in_valid, in_ready => in_ready, in_data => in_data,
          out_valid => out_valid, out_ready => out_ready, out_data => out_data,
          count => count
        );
    when 1 =>
      dut : entity work.fifo_count
        generic map (ADDR_BITS => ADDR_BITS, WIDTH => WIDTH)
        port map (
          clk => clk, rst => rst,
          in_valid => in_valid, in_ready => in_ready, in_data => in_data,
          out_valid => out_valid, out_ready => out_ready, out_data => out_data,
          count => count
        );
    when others =>
      dut : entity work.fifo_ram
        generic map (ADDR_BITS => ADDR_BITS, WIDTH => WIDTH)
        port map (
          clk => clk, rst => rst,
          in_valid => in_valid, in_ready => in_ready, in_data => in_data,
          out_valid => out_valid, out_ready => out_ready, out_data => out_data,
          count => count
        );
  end generate;

  rules : entity work.fifo_rules
    generic map (ADDR_BITS => ADDR_BITS, WIDTH => WIDTH)
    port map (
      clk => clk, rst => rst,
      in_valid => in_valid, in_ready => in_ready, in_data => in_data,
      out_valid => out_valid, out_ready => out_ready, out_data => out_data,
      count => count, choose => choose
    );
  -- end:designs

  words : entity work.stream_contract
    generic map (WIDTH => WIDTH, SOURCE => true)
    port map (
      clk   => clk,
      rst   => rst,
      valid => out_valid,
      ready => out_ready,
      data  => out_data
    );

  started <= '1' when rising_edge(clk);
  assume always started = '1' or rst = '1';

end architecture;
