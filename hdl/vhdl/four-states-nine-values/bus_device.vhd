library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- One device on the shared lines. It lets go of them unless it is asked.
entity bus_device is
  generic (
    ADDRESS_OF_DEVICE : natural range 0 to 3 := 0
  );
  port (
    read    : in  std_logic;
    address : in  std_logic_vector(1 downto 0);
    value   : in  std_logic_vector(7 downto 0);
    line    : out std_logic_vector(7 downto 0)
  );
end entity;

architecture sim of bus_device is
begin

  -- listing:body
  line <= value when read = '1' and unsigned(address) = ADDRESS_OF_DEVICE else (others => 'Z');
  -- end:body

end architecture;
