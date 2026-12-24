library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity max4_chain is
  port (
    clk     : in  std_ulogic;
    a       : in  unsigned(7 downto 0);
    b       : in  unsigned(7 downto 0);
    c       : in  unsigned(7 downto 0);
    d       : in  unsigned(7 downto 0);
    largest : out unsigned(7 downto 0)
  );
end entity;

architecture rtl of max4_chain is
  signal a_reg, b_reg, c_reg, d_reg : unsigned(7 downto 0);
  signal max_ab, max_abc, max_all : unsigned(7 downto 0);
begin
  -- listing:compare
  max_ab  <= a_reg when a_reg > b_reg else b_reg;
  max_abc <= max_ab when max_ab > c_reg else c_reg;
  max_all <= max_abc when max_abc > d_reg else d_reg;
  -- end:compare

  -- listing:registers
  process (clk)
  begin
    if rising_edge(clk) then
      a_reg   <= a;
      b_reg   <= b;
      c_reg   <= c;
      d_reg   <= d;
      largest <= max_all;
    end if;
  end process;
  -- end:registers
end architecture;
