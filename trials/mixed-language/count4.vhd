-- The register, in VHDL, using the SystemVerilog adder.
library ieee;
use ieee.std_logic_1164.all;

entity count4 is
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    q   : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl_reg of count4 is
  component incr is
    port (
      a : in  std_logic_vector(3 downto 0);
      y : out std_logic_vector(3 downto 0)
    );
  end component;

  signal value, nxt : std_logic_vector(3 downto 0) := "0000";
begin
  u_incr : incr port map (a => value, y => nxt);

  process (clk) is
  begin
    if rising_edge(clk) then
      if rst = '1' then
        value <= "0000";
      else
        value <= nxt;
      end if;
    end if;
  end process;

  q <= value;
end architecture;
