-- A valid/ready stage whose ports are one record type with two mode views.
library ieee;
use ieee.std_logic_1164.all;

package bus_pkg is
  type bus_t is record
    valid : std_logic;
    data  : std_logic_vector(7 downto 0);
    ready : std_logic;
  end record;

  view source of bus_t is
    valid : out;
    data  : out;
    ready : in;
  end view;

  alias sink is source'converse;
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.bus_pkg.all;

entity dut is
  port (
    s : view sink;
    m : view source
  );
end entity;

architecture rtl_view of dut is
begin
  m.valid <= s.valid;
  m.data  <= not s.data;
  s.ready <= m.ready;
end architecture;
