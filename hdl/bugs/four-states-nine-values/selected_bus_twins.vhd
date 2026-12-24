library ieee;
use ieee.std_logic_1164.all;

-- Bug: the last device has been given the address of the one before it.
entity selected_bus is
  port (
    read    : in  std_logic;
    address : in  std_logic_vector(1 downto 0);
    values  : in  std_logic_vector(31 downto 0);
    line    : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of selected_bus is
  signal shares : std_logic_vector(31 downto 0);
begin

  -- listing:body
  g_device : for i in 0 to 3 generate
    device : entity work.gated_device
      generic map (
        ADDRESS_OF_DEVICE => minimum(i, 2)
      )
      port map (
        read    => read,
        address => address,
        value   => values(8 * i + 7 downto 8 * i),
        share   => shares(8 * i + 7 downto 8 * i)
      );
  end generate;

  line <= shares(31 downto 24) or shares(23 downto 16) or shares(15 downto 8) or shares(7 downto 0);
  -- end:body

end architecture;
