library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity max4_pipe is
  port (
    clk     : in  std_ulogic;
    a       : in  unsigned(7 downto 0);
    b       : in  unsigned(7 downto 0);
    c       : in  unsigned(7 downto 0);
    d       : in  unsigned(7 downto 0);
    largest : out unsigned(7 downto 0)
  );
end entity;

architecture rtl of max4_pipe is
  signal a_reg, b_reg, c_reg, d_reg : unsigned(7 downto 0);
  signal max_ab, max_cd, max_all : unsigned(7 downto 0);
  signal ab_reg, cd_reg : unsigned(7 downto 0);
begin
  -- listing:compare
  max_ab  <= a_reg when a_reg > b_reg else b_reg;
  max_cd  <= c_reg when c_reg > d_reg else d_reg;
  max_all <= ab_reg when ab_reg > max_cd else max_cd;
  -- end:compare

  -- listing:registers
  process (clk)
  begin
    if rising_edge(clk) then
      a_reg   <= a;
      b_reg   <= b;
      c_reg   <= c;
      d_reg   <= d;
      ab_reg  <= max_ab;
      cd_reg  <= max_cd;
      largest <= max_all;
    end if;
  end process;
  -- end:registers
end architecture;
