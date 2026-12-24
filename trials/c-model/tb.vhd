-- Every input pair, design against the C model.
package model is
  function sat_add(a, b : integer) return integer;
  attribute foreign of sat_add : function is "VHPIDIRECT sat_add";
end package;

package body model is
  function sat_add(a, b : integer) return integer is
  begin
    report "sat_add was not linked to C" severity failure;
    return 0;
  end function;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.model.all;

entity tb is
end entity;

architecture test of tb is
  signal a, b, y : std_logic_vector(7 downto 0);
begin
  dut : entity work.satadd port map (a => a, b => b, y => y);

  process
  begin
    for i in 0 to 255 loop
      for j in 0 to 255 loop
        a <= std_logic_vector(to_unsigned(i, 8));
        b <= std_logic_vector(to_unsigned(j, 8));
        wait for 1 ns;
        assert to_integer(unsigned(y)) = sat_add(i, j)
          report "MISMATCH a=" & integer'image(i) & " b=" & integer'image(j)
            & " design=" & integer'image(to_integer(unsigned(y)))
            & " model=" & integer'image(sat_add(i, j))
          severity failure;
      end loop;
    end loop;
    report "PASS 65536 pairs";
    finish;
  end process;
end architecture;
