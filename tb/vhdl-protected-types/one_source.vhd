-- Two processes that draw from one source of random numbers at the same clock edge.
use std.env.finish;
use work.shared_parts.all;

entity one_source is
end entity;

architecture test of one_source is
  signal clk : bit := '0';
  shared variable random : random_source;
begin
  clk <= not clk after 5 ns;

  -- listing:order
  process
  begin
    random.start(7);
    wait for 20 ns;
    report "pass: the numbers are printed";
    finish;
  end process;

  one : process (clk)
  begin
    if clk'event and clk = '1' then
      report "one draws " & to_string(random.number(0, 99));
    end if;
  end process;

  two : process (clk)
  begin
    if clk'event and clk = '1' then
      report "two draws " & to_string(random.number(0, 99));
    end if;
  end process;
  -- end:order
end architecture;
