library ieee;
use ieee.std_logic_1164.all;

entity bitwise_crossing is
  generic (
    WIDTH  : integer range 1 to integer'high := 4;
    STAGES : integer range 2 to integer'high := 2
  );
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    d   : in  std_logic_vector(WIDTH - 1 downto 0);
    q   : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of bitwise_crossing is
begin

  -- listing:body
  each : for i in 0 to WIDTH - 1 generate
    one_bit : entity work.synchronizer
      generic map (STAGES => STAGES)
      port map (
        clk => clk,
        rst => rst,
        d   => d(i),
        q   => q(i)
      );
  end generate;
  -- end:body

end architecture;
