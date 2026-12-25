-- Joins two streams into one. The first input goes first, but a waiting offer is never exchanged.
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
  signal held   : std_logic;
  signal chosen : std_logic;
  signal pick   : std_logic;
begin

  pick      <= chosen when held else not in_valid(0);
  out_valid <= in_valid(1) when pick else in_valid(0);
  out_data  <= in_data(15 downto 8) when pick else in_data(7 downto 0);

  in_ready(0) <= out_ready and not pick;
  in_ready(1) <= out_ready and pick;

  process (clk)
  begin
    if rising_edge(clk) then
      held   <= not rst and out_valid and not out_ready;
      chosen <= pick;
    end if;
  end process;
  -- end:body

end architecture;
