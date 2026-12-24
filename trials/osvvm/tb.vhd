-- Random enables and resets, checked against a model until every count value is covered.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library osvvm;
context osvvm.OsvvmContext;

entity tb is
end entity;

architecture sim of tb is
  signal clk   : std_logic := '0';
  signal rst   : std_logic := '1';
  signal en    : std_logic := '0';
  signal count : std_logic_vector(1 downto 0);
  signal done  : boolean := false;
begin
  dut : entity work.counter port map (clk => clk, rst => rst, en => en, count => count);

  clk <= not clk after 5 ns when not done else '0';

  stimulus : process
    variable rnd   : RandomPType;
    variable model : natural range 0 to 3 := 0;
    variable id    : AlertLogIDType;
    variable cov   : CoverageIDType;
  begin
    SetTestName("tb");
    id  := NewID("counter");
    cov := NewID("count values");
    AddBins(cov, "count", 5, GenBin(0, 3));
    rnd.InitSeed(1);

    wait until rising_edge(clk);
    for cycle in 1 to 200 loop
      wait until falling_edge(clk);
      rst <= '1' when rnd.RandInt(0, 19) = 0 else '0';
      en  <= '1' when rnd.RandInt(0, 3) > 0 else '0';
      wait until rising_edge(clk);
      if rst = '1' then
        model := 0;
      elsif en = '1' then
        model := (model + 1) mod 4;
      end if;
      wait for 1 ns;
      AffirmIfEqual(id, to_integer(unsigned(count)), model, "count");
      ICover(cov, model);
      exit when IsCovered(cov);
    end loop;

    WriteBin(cov);
    AlertIfNot(id, IsCovered(cov), "coverage goal missed");
    ReportAlerts;
    done <= true;
    wait;
  end process;
end architecture;
