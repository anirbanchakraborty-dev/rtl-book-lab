library ieee;
use ieee.std_logic_1164.all;

entity tb is
end entity;

architecture sim of tb is
  signal clk, rst, en : std_logic := '0';
  signal count        : std_logic_vector(1 downto 0);
begin
  dut : entity work.counter port map (clk => clk, rst => rst, en => en, count => count);

  stimulus : process
  begin
    for i in 0 to 15 loop
      rst <= '1' when i < 2 else '0';
      en  <= '1' when i < 10 else '0';
      wait for 5 ns;
      clk <= '1';
      wait for 5 ns;
      clk <= '0';
    end loop;
    report "stimulus done";
    wait;
  end process;
end architecture;
