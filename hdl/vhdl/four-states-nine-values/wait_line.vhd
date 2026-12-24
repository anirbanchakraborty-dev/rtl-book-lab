library ieee;
use ieee.std_logic_1164.all;

-- Three devices on one line with a pull-up resistor. Any of them can hold it at 0.
entity wait_line is
  port (
    hold    : in  std_logic_vector(2 downto 0);
    line    : out std_logic;
    waiting : out std_logic
  );
end entity;

architecture sim of wait_line is
begin

  -- listing:body
  line <= 'H';

  g_device : for i in 0 to 2 generate
    line <= '0' when hold(i) = '1' else 'Z';
  end generate;

  waiting <= not line;
  -- end:body

end architecture;
