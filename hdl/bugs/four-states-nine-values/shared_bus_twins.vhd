library ieee;
use ieee.std_logic_1164.all;

-- Bug: the last device has been given the address of the one before it.
entity shared_bus is
  port (
    read    : in  std_logic;
    address : in  std_logic_vector(1 downto 0);
    values  : in  std_logic_vector(31 downto 0);
    line    : out std_logic_vector(7 downto 0)
  );
end entity;

architecture sim of shared_bus is
begin

  -- listing:body
  g_device : for i in 0 to 3 generate
    device : entity work.bus_device
      generic map (
        ADDRESS_OF_DEVICE => minimum(i, 2)
      )
      port map (
        read    => read,
        address => address,
        value   => values(8 * i + 7 downto 8 * i),
        line    => line
      );
  end generate;
  -- end:body

end architecture;
