-- Counts the ones of the words of two streams.
library ieee;
use ieee.std_logic_1164.all;

entity merged_ones is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic_vector(1 downto 0);
    in_ready  : out std_logic_vector(1 downto 0);
    in_data   : in  std_logic_vector(15 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of merged_ones is
  -- listing:body
  signal word_valid : std_logic;
  signal word_ready : std_logic;
  signal word       : std_logic_vector(7 downto 0);
begin

  merge : entity work.merge_two
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => in_valid,
      in_ready  => in_ready,
      in_data   => in_data,
      out_valid => word_valid,
      out_ready => word_ready,
      out_data  => word
    );

  ones : entity work.ones_in_place
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => word_valid,
      in_ready  => word_ready,
      in_data   => word,
      out_valid => out_valid,
      out_ready => out_ready,
      out_data  => out_data
    );
  -- end:body

end architecture;
