library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A reading is the number of a channel and the level that was measured there.
package meter_types is
  -- listing:types
  subtype level_t is signed(7 downto 0);

  type reading_t is record
    channel : unsigned(3 downto 0);
    level   : level_t;
  end record;
  -- end:types
end package;
