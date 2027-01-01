-- The total crosses as a binary number.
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
  signal number : unsigned(WIDTH - 1 downto 0);
  signal seen   : std_logic_vector(WIDTH - 1 downto 0);
begin

  process (in_clk)
  begin
    if rising_edge(in_clk) then
      if in_rst then
        number <= (others => '0');
      elsif enter then
        number <= number + 1;
      end if;
    end if;
  end process;

  to_display : entity work.bitwise_crossing
    generic map (WIDTH => WIDTH)
    port map (
      clk => out_clk,
      rst => out_rst,
      d   => std_logic_vector(number),  -- the fault
      q   => seen
    );

  total <= unsigned(seen);

end architecture;
