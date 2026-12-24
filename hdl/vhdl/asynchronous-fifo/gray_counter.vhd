library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gray_counter is
  generic (
    WIDTH : integer range 2 to integer'high := 4
  );
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    enable : in  std_logic;
    bin    : out unsigned(WIDTH - 1 downto 0);
    gray   : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of gray_counter is
  -- listing:body
  signal bin_next : unsigned(WIDTH - 1 downto 0);
begin

  bin_next <= bin + 1 when enable = '1' else bin;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        bin  <= (others => '0');
        gray <= (others => '0');
      else
        bin  <= bin_next;
        gray <= std_logic_vector(bin_next xor (bin_next srl 1));
      end if;
    end if;
  end process;
  -- end:body

end architecture;
