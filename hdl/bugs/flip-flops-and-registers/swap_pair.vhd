-- Planted fault: variables in place of signals, so b takes the value a has
-- just been given.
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
    variable a_now : std_logic_vector(7 downto 0);
    variable b_now : std_logic_vector(7 downto 0);
  begin
    if rising_edge(clk) then
      if load = '1' then
        a_now := a_in;
        b_now := b_in;
      else
        a_now := b_now;
        b_now := a_now;
      end if;
      a <= a_now;
      b <= b_now;
    end if;
  end process;

end architecture;
