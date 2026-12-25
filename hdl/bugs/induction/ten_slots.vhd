library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Counts through nine slots, 0 to 8, and starts again at 0.
entity slot_counter is
  port (
    clk  : in  std_logic;
    rst  : in  std_logic;
    en   : in  std_logic;
    slot : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of slot_counter is
  signal count : unsigned(3 downto 0);
begin

  slot <= std_logic_vector(count);

  -- listing:body
  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        count <= (others => '0');
      elsif en then
        -- The planted fault: the counter goes back one slot too late.
        count <= (others => '0') when count = 9 else count + 1;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
