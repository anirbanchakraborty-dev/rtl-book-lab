-- How many draws it takes to see all 64 values, blind and aimed at the gaps of a coverage model.
library osvvm;
context osvvm.OsvvmContext;

entity gaps_demo is
end entity;

architecture test of gaps_demo is
begin
  process
    variable random : RandomPType;
    variable sum    : natural;

    -- listing:draws
    impure function draws_needed(name : string; aimed : boolean) return natural is
      constant values : CoverageIDType := NewID(name);
      variable value, draws : natural := 0;
    begin
      AddBins(values, GenBin(0, 63));
      InitSeed(values, name);
      while not IsCovered(values) loop
        value := GetRandPoint(values) when aimed else random.RandInt(0, 63);
        ICover(values, value);
        draws := draws + 1;
      end loop;
      return draws;
    end function;
    -- end:draws
  begin
    SetTestName("gaps_demo");
    random.InitSeed("gaps 7");
    for aimed in boolean loop
      sum := 0;
      for run in 1 to 20 loop
        sum := sum + draws_needed(to_string(aimed) & " " & to_string(run), aimed);
      end loop;
      log("aimed " & to_string(aimed) & ": " & to_string(sum) & " draws in 20 runs");
      AffirmIf(sum >= 20 * 64, "no run is shorter than 64 draws");
    end loop;
    EndOfTestReports;
    std.env.finish(GetAlertCount);
  end process;
end architecture;
