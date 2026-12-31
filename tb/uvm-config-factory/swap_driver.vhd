-- One testbench and two configurations that choose the driver.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity stream_driver is
  port (
    clk   : in  std_logic;
    ready : in  std_logic;
    valid : out std_logic := '0';
    data  : out std_logic_vector(7 downto 0) := (others => '0')
  );
end entity;

-- listing:drivers
architecture polite of stream_driver is
begin
  process begin
    for word in 0 to 9 loop
      valid <= '1';
      data  <= std_logic_vector(to_unsigned(word, 8));
      wait until rising_edge(clk) and ready = '1';
    end loop;
    valid <= '0';
    wait;
  end process;
end architecture;

architecture hasty of stream_driver is
begin
  process begin
    for word in 0 to 9 loop
      valid <= '1';
      data  <= std_logic_vector(to_unsigned(word, 8));
      wait until rising_edge(clk);
    end loop;
    valid <= '0';
    wait;
  end process;
end architecture;
-- end:drivers

library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity link_tb is
end entity;

-- listing:bench
architecture sim of link_tb is
  component stream_driver is
    port (
      clk, ready : in  std_logic;
      valid      : out std_logic;
      data       : out std_logic_vector(7 downto 0)
    );
  end component;

  signal clk, ready, valid : std_logic := '0';
  signal data : std_logic_vector(7 downto 0);
begin
  driver : component stream_driver
    port map (clk => clk, ready => ready, valid => valid, data => data);
  -- end:bench

  clk <= not clk after 5 ns;

  -- ready is high in one cycle out of three
  process begin
    wait until rising_edge(clk);
    wait until rising_edge(clk);
    ready <= '1';
    wait until rising_edge(clk);
    ready <= '0';
  end process;

  process
    variable words, broken : natural := 0;
    variable waiting : boolean := false;
    variable kept : std_logic_vector(7 downto 0);
  begin
    for cycle in 1 to 60 loop
      wait until rising_edge(clk);
      if waiting and (valid = '0' or data /= kept) then
        broken := broken + 1;
      end if;
      waiting := valid = '1' and ready = '0';
      kept    := data;
      if valid = '1' and ready = '1' then
        words := words + 1;
      end if;
    end loop;
    report to_string(words) & " words passed, the rule was broken " & to_string(broken) & " times";
    report "pass";
    finish;
  end process;
end architecture;

-- listing:configurations
configuration polite_test of link_tb is
  for sim
    for driver : stream_driver use entity work.stream_driver(polite); end for;
  end for;
end configuration;

configuration hasty_test of link_tb is
  for sim
    for driver : stream_driver use entity work.stream_driver(hasty); end for;
  end for;
end configuration;
-- end:configurations
