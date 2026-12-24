library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The same device for the inside of a chip. It gives zeros unless it is asked.
entity gated_device is
  generic (
    ADDRESS_OF_DEVICE : natural range 0 to 3 := 0
  );
  port (
    read    : in  std_logic;
    address : in  std_logic_vector(1 downto 0);
    value   : in  std_logic_vector(7 downto 0);
    share   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of gated_device is
begin

  -- listing:body
  share <= value when read = '1' and unsigned(address) = ADDRESS_OF_DEVICE else (others => '0');
  -- end:body

end architecture;
