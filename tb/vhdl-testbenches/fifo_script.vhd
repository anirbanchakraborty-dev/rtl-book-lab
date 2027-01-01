-- Reading the script of the FIFO testbench: one word per line, with the pauses before it goes in and comes out.
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

package fifo_script is
  -- listing:step
  subtype byte is std_logic_vector(7 downto 0);

  type step is record
    word       : byte;
    before_in  : natural;
    before_out : natural;
  end record;
  -- end:step

  procedure next_step(file script : text; number : inout natural; found : out boolean; what : out step);
end package;

package body fifo_script is
  -- listing:next
  procedure next_step(file script : text; number : inout natural; found : out boolean; what : out step) is
    variable row : line;
    variable pause_in, pause_out : integer;
    variable good_word, good_in, good_out : boolean;
  begin
    found := false;
    while not endfile(script) loop
      readline(script, row);
      number := number + 1;
      next when row'length = 0;
      next when row(row'left) = '#';
      hread(row, what.word, good_word);
      read(row, pause_in, good_in);
      read(row, pause_out, good_out);
      assert good_word and good_in and good_out and pause_in >= 0 and pause_out >= 0
        report "line " & to_string(number) & " of the script cannot be read" severity failure;
      what.before_in := pause_in;
      what.before_out := pause_out;
      found := true;
      return;
    end loop;
  end procedure;
  -- end:next
end package body;
