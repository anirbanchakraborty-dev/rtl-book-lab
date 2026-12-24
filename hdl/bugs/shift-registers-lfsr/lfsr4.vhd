library ieee;
use ieee.std_logic_1164.all;

entity lfsr4 is
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    q   : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of lfsr4 is
  signal bits     : std_logic_vector(3 downto 0);
  signal next_bit : std_logic;
begin

  next_bit <= bits(3) xor bits(2);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        bits <= "0000";
      else
        bits <= bits(2 downto 0) & next_bit;
      end if;
    end if;
  end process;

  q <= bits;

end architecture;
