library ieee;
use ieee.std_logic_1164.all;

entity lfsr8 is
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of lfsr8 is
  signal bits     : std_logic_vector(7 downto 0);
  signal next_bit : std_logic;
begin

  next_bit <= bits(7) xor bits(6) xor bits(5) xor bits(0);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        bits <= "00000001";
      else
        bits <= bits(6 downto 0) & next_bit;
      end if;
    end if;
  end process;

  q <= bits;

end architecture;
