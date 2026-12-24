library ieee;
use ieee.std_logic_1164.all;

entity synchronizer is
  generic (
    STAGES : integer range 2 to integer'high := 2
  );
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic
  );
end entity;

architecture rtl of synchronizer is
  -- listing:body
  signal chain : std_logic_vector(STAGES downto 1);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        chain <= (others => '0');
      else
        chain <= chain(STAGES - 1 downto 1) & d;
      end if;
    end if;
  end process;

  q <= chain(STAGES);
  -- end:body

end architecture;
