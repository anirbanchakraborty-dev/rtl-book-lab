library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The FIFO with its own checks, and a watcher on each of its two handshakes.
entity fifo_watched is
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

architecture rtl of fifo_watched is
begin

  fifo : entity work.fifo_checked
    generic map (
      ADDR_BITS => ADDR_BITS,
      WIDTH     => WIDTH
    )
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => in_valid,
      in_ready  => in_ready,
      in_data   => in_data,
      out_valid => out_valid,
      out_ready => out_ready,
      out_data  => out_data,
      count     => count
    );

  -- listing:checkers
  input_side : entity work.handshake_checks
    generic map (
      WIDTH => WIDTH
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => in_valid,
      ready => in_ready,
      data  => in_data
    );

  output_side : entity work.handshake_checks
    generic map (
      WIDTH => WIDTH
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => out_valid,
      ready => out_ready,
      data  => out_data
    );
  -- end:checkers

end architecture;
