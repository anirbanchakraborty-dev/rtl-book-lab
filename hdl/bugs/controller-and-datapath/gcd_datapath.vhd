library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gcd_datapath is
  port (
    clk      : in  std_logic;
    load     : in  std_logic;
    swap     : in  std_logic;
    subtract : in  std_logic;
    a_in     : in  std_logic_vector(7 downto 0);
    b_in     : in  std_logic_vector(7 downto 0);
    a        : out std_logic_vector(7 downto 0);
    a_less   : out std_logic;
    b_zero   : out std_logic
  );
end entity;

architecture rtl of gcd_datapath is
  signal a_reg, b_reg : unsigned(7 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if load = '1' then
        a_reg <= unsigned(a_in);
        b_reg <= unsigned(b_in);
      elsif swap = '1' then
        a_reg <= b_reg;
        b_reg <= a_reg;
      elsif subtract = '1' then
        a_reg <= a_reg - b_reg;
      end if;
    end if;
  end process;

  a      <= std_logic_vector(a_reg);
  a_less <= '1' when a_reg <= b_reg else '0';
  b_zero <= '1' when b_reg = 0 else '0';

end architecture;
