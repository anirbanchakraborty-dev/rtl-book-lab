-- A VHDL testbench around the SystemVerilog counter.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb is
end entity;

architecture test of tb is
  component count4 is
    port (
      clk : in  std_logic;
      rst : in  std_logic;
      q   : out std_logic_vector(3 downto 0)
    );
  end component;

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal q   : std_logic_vector(3 downto 0);
begin
  dut : count4 port map (clk => clk, rst => rst, q => q);

  process
    procedure tick is
    begin
      wait for 5 ns;
      clk <= '1';
      wait for 5 ns;
      clk <= '0';
    end procedure;
  begin
    tick;
    rst <= '0';
    for i in 1 to 20 loop
      tick;
      assert to_integer(unsigned(q)) = i mod 16
        report "count mismatch at step " & integer'image(i)
        severity failure;
    end loop;
    report "mixed design counted 20 steps correctly";
    wait;
  end process;
end architecture;
