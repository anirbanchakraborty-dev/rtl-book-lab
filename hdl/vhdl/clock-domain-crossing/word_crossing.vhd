library ieee;
use ieee.std_logic_1164.all;

entity word_crossing is
  generic (
    WIDTH  : integer range 1 to integer'high := 8;
    STAGES : integer range 2 to integer'high := 2
  );
  port (
    in_clk    : in  std_logic;
    in_rst    : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(WIDTH - 1 downto 0);
    out_clk   : in  std_logic;
    out_rst   : in  std_logic;
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of word_crossing is
  -- listing:source
  signal request, request_seen : std_logic;
  signal answer, answer_seen   : std_logic;
  signal word                  : std_logic_vector(WIDTH - 1 downto 0);
begin

  -- The domain of in_clk
  in_ready <= request xnor answer_seen;

  process (in_clk)
  begin
    if rising_edge(in_clk) then
      if in_rst then
        request <= '0';
      elsif in_valid and in_ready then
        request <= not request;
      end if;

      if in_valid and in_ready then
        word <= in_data;
      end if;
    end if;
  end process;

  answer_to_in : entity work.synchronizer
    generic map (STAGES => STAGES)
    port map (
      clk => in_clk,
      rst => in_rst,
      d   => answer,
      q   => answer_seen
    );
  -- end:source

  -- listing:sink
  -- The domain of out_clk
  request_to_out : entity work.synchronizer
    generic map (STAGES => STAGES)
    port map (
      clk => out_clk,
      rst => out_rst,
      d   => request,
      q   => request_seen
    );

  out_valid <= request_seen xor answer;
  out_data  <= word;

  process (out_clk)
  begin
    if rising_edge(out_clk) then
      if out_rst then
        answer <= '0';
      elsif out_valid and out_ready then
        answer <= not answer;
      end if;
    end if;
  end process;
  -- end:sink

end architecture;
