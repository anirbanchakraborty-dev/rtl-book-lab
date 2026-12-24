library ieee;
use ieee.std_logic_1164.all;

entity swap_pair is
  port (
    clk  : in  std_logic;
    load : in  std_logic;
    a_in : in  std_logic_vector(7 downto 0);
    b_in : in  std_logic_vector(7 downto 0);
    a    : out std_logic_vector(7 downto 0);
    b    : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of swap_pair is
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if load = '1' then
        a <= a_in;
        b <= b_in;
      else
        a <= b;
        b <= a;
      end if;
    end if;
  end process;

end architecture;
