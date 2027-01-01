-- The first three draws of OSVVM's random source after eight neighboring seeds.
library osvvm;
context osvvm.OsvvmContext;

entity first_draws is
end entity;

architecture test of first_draws is
begin
  -- listing:draws
  process
    variable random : RandomPType;
    variable a, b, c : integer;
  begin
    SetTestName("first_draws");
    SetLogEnable(PASSED, false);
    for seed in 1 to 8 loop
      random.InitSeed("writer " & to_string(seed));
      a := random.RandInt(0, 99);
      b := random.RandInt(0, 99);
      c := random.RandInt(0, 99);
      log("writer " & to_string(seed) & ": " & to_string(a) & " " & to_string(b) & " " & to_string(c));
      AffirmIf(a <= 99 and b <= 99 and c <= 99, "three draws in the range");
    end loop;
    EndOfTestReports;
    std.env.finish(GetAlertCount);
  end process;
  -- end:draws
end architecture;
