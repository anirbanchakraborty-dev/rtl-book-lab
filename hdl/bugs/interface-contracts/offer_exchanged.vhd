-- The planted fault: a word of the first input takes the place of an offer that still waits.
library ieee;
use ieee.std_logic_1164.all;

entity merge_two is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic_vector(1 downto 0);
    in_ready  : out std_logic_vector(1 downto 0);
    in_data   : in  std_logic_vector(15 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of merge_two is
  -- listing:body
  signal pick : std_logic;
begin

  pick      <= not in_valid(0);
  out_valid <= in_valid(1) when pick else in_valid(0);
  out_data  <= in_data(15 downto 8) when pick else in_data(7 downto 0);

  in_ready(0) <= out_ready and not pick;
  in_ready(1) <= out_ready and pick;
  -- end:body

end architecture;
