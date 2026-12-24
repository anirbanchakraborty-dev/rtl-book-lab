library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.sizes.all;

entity mod_counter is
  generic (
    MODULUS : integer range 2 to integer'high := 10
  );
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    en    : in  std_logic;
    count : out std_logic_vector(bits_for(MODULUS) - 1 downto 0);
    last  : out std_logic
  );
end entity;

architecture rtl of mod_counter is
  signal value : unsigned(count'range);
begin

  last <= '1' when en = '1' and (and value) = '1' else '0';  -- fault: the largest value these bits hold

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' or last = '1' then
        value <= (others => '0');
      elsif en = '1' then
        value <= value + 1;
      end if;
    end if;
  end process;

  count <= std_logic_vector(value);

end architecture;
