-- The random numbers of OSVVM: five ways to draw a value from 0 to 9, and what each of them prefers.
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
library osvvm;
context osvvm.OsvvmContext;

entity random_tour is
end entity;

architecture test of random_tour is
  constant DRAWS : positive := 10000;
begin
  -- listing:tour
  process
    variable random : RandomPType;
    variable seen   : integer_vector(0 to 9) := (others => 0);

    procedure add(variable counts : inout integer_vector; value : integer) is
    begin
      counts(value) := counts(value) + 1;
    end procedure;

    procedure show(name : string) is
      variable row   : line;
      variable total : natural := 0;
    begin
      write(row, name);
      for value in seen'range loop
        write(row, seen(value), right, 6);
        total := total + seen(value);
      end loop;
      log(row.all);
      AffirmIfEqual(total, DRAWS, "values counted");
      deallocate(row);
      seen := (others => 0);
    end procedure;
  begin
    SetTestName("random_tour");
    SetLogEnable(PASSED, false);
    random.InitSeed("tour 7");

    for i in 1 to DRAWS loop
      add(seen, random.RandInt(0, 9));
    end loop;
    show("RandInt    ");
    for i in 1 to DRAWS loop
      add(seen, random.FavorSmall(0, 9));
    end loop;
    show("FavorSmall ");
    for i in 1 to DRAWS loop
      add(seen, random.FavorBig(0, 9));
    end loop;
    show("FavorBig   ");
    for i in 1 to DRAWS loop
      add(seen, random.Normal(5.0, 1.5, 0, 9));
    end loop;
    show("Normal     ");
    for i in 1 to DRAWS loop
      add(seen, random.DistValInt(((0, 6), (1, 3), (9, 1))));
    end loop;
    show("DistValInt ");

    EndOfTestReports;
    std.env.finish(GetAlertCount);
  end process;
  -- end:tour
end architecture;
