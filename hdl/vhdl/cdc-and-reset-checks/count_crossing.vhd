-- Visitors are counted on one clock, and the total is shown on another.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity count_crossing is
  generic (
    WIDTH : integer range 2 to integer'high := 8
  );
  port (
    in_clk  : in  std_logic;
    in_rst  : in  std_logic;
    enter   : in  std_logic;
    out_clk : in  std_logic;
    out_rst : in  std_logic;
    total   : out unsigned(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of count_crossing is
  -- listing:body
  signal code, code_seen : std_logic_vector(WIDTH - 1 downto 0);
begin

  visitors : entity work.gray_counter
    generic map (WIDTH => WIDTH)
    port map (
      clk    => in_clk,
      rst    => in_rst,
      enable => enter,
      bin    => open,
      gray   => code
    );

  to_display : entity work.bitwise_crossing
    generic map (WIDTH => WIDTH)
    port map (
      clk => out_clk,
      rst => out_rst,
      d   => code,
      q   => code_seen
    );

  -- Back from the Gray code to a number: each bit is the XOR of all code bits from its place up.
  to_number : for i in total'range generate
    total(i) <= xor code_seen(WIDTH - 1 downto i);
  end generate;
  -- end:body

end architecture;
