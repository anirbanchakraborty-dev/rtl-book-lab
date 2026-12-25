library ieee;
use ieee.std_logic_1164.all;

-- Keeps the largest value of any type that has a function "<".
package peak_pkg is
  generic (
    type value_t;
    function "<" (a, b : value_t) return boolean is <>
  );

  type peak_t is record
    seen  : std_logic;
    value : value_t;
  end record;

  function next_peak (peak : peak_t; valid : std_logic; value : value_t) return peak_t;
end package;

package body peak_pkg is

  function next_peak (peak : peak_t; valid : std_logic; value : value_t) return peak_t is
  begin
    if valid = '1' and (peak.seen = '0' or peak.value < value) then
      return (seen => '1', value => value);
    end if;
    return peak;
  end function;

end package body;
