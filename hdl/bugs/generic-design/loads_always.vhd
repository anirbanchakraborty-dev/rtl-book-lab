library ieee;
use ieee.std_logic_1164.all;

-- FAULT: a reading that waits is overwritten.
-- A register slice for a payload of any type, as a record and two functions.
package slice_pkg is
  -- listing:head
  generic (
    type payload_t
  );

  type slice_t is record
    full : std_logic;
    word : payload_t;
  end record;

  function can_take (slice : slice_t; out_ready : std_logic) return std_logic;

  function next_slice (
    slice     : slice_t;
    in_valid  : std_logic;
    in_data   : payload_t;
    out_ready : std_logic
  ) return slice_t;
  -- end:head
end package;

package body slice_pkg is

  -- listing:body
  function can_take (slice : slice_t; out_ready : std_logic) return std_logic is
  begin
    return not slice.full or out_ready;
  end function;

  function next_slice (
    slice     : slice_t;
    in_valid  : std_logic;
    in_data   : payload_t;
    out_ready : std_logic
  ) return slice_t is
  begin
    if can_take(slice, out_ready) then
      return (full => in_valid, word => in_data);
    end if;
    return (full => slice.full, word => in_data);
  end function;
  -- end:body

end package body;
