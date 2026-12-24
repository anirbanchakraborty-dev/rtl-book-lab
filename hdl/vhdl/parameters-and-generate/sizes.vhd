package sizes is

  -- The number of bits that can tell this many values apart.
  function bits_for(values : positive) return natural;

end package;

package body sizes is

  function bits_for(values : positive) return natural is
    variable bits  : natural := 0;
    variable reach : natural := values - 1;
  begin
    while reach > 0 loop
      reach := reach / 2;
      bits  := bits + 1;
    end loop;
    return bits;
  end function;

end package body;
