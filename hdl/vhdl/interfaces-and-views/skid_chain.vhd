library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.stream_pkg.all;

-- STAGES skid buffers in a row, with a counter on the last link.
entity skid_chain is
  generic (
    WIDTH  : positive := 8;
    STAGES : positive := 3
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
    count     : out unsigned(7 downto 0)
  );
end entity;

architecture rtl of skid_chain is
  -- listing:links
  signal links : stream_array(0 to STAGES)(data(WIDTH - 1 downto 0));
begin

  g_stage : for i in 0 to STAGES - 1 generate
    stage : entity work.skid_stage
      port map (
        clk        => clk,
        rst        => rst,
        upstream   => links(i),
        downstream => links(i + 1)
      );
  end generate;

  counter : entity work.word_counter
    port map (
      clk   => clk,
      rst   => rst,
      link  => links(STAGES),
      count => count
    );
  -- end:links

  -- listing:ends
  links(0).valid <= in_valid;
  links(0).data  <= in_data;
  in_ready       <= links(0).ready;

  out_valid           <= links(STAGES).valid;
  out_data            <= links(STAGES).data;
  links(STAGES).ready <= out_ready;
  -- end:ends

end architecture;
