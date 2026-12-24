library ieee;
use ieee.std_logic_1164.all;

entity chain is
  generic (
    WIDTH  : positive             := 8;
    STAGES : positive             := 4;
    SKID   : natural range 0 to 1 := 1
  );
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(WIDTH - 1 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of chain is
  -- listing:signals
  type words_t is array (STAGES downto 0) of std_logic_vector(WIDTH - 1 downto 0);
  signal valid : std_logic_vector(STAGES downto 0);
  signal ready : std_logic_vector(STAGES downto 0);
  signal data  : words_t;
  -- end:signals
begin

  -- listing:body
  valid(0)      <= in_valid;
  in_ready      <= ready(0);
  data(0)       <= in_data;
  out_valid     <= valid(STAGES);
  ready(STAGES) <= out_ready;
  out_data      <= data(STAGES);

  g_stage : for i in 0 to STAGES - 1 generate
    g_kind : if SKID = 1 generate
      stage : entity work.skid_buffer
        generic map (
          WIDTH => WIDTH
        )
        port map (
          clk       => clk,
          rst       => rst,
          in_valid  => valid(i),
          in_ready  => ready(i),
          in_data   => data(i),
          out_valid => valid(i + 1),
          out_ready => ready(i + 1),
          out_data  => data(i + 1)
        );
    else generate
      stage : entity work.stream_register
        generic map (
          WIDTH => WIDTH
        )
        port map (
          clk       => clk,
          rst       => rst,
          in_valid  => valid(i),
          in_ready  => ready(i),
          in_data   => data(i),
          out_valid => valid(i + 1),
          out_ready => ready(i + 1),
          out_data  => data(i + 1)
        );
    end generate;
  end generate;
  -- end:body

end architecture;
