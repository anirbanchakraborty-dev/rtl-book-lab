library ieee;
use ieee.std_logic_1164.all;

entity two_drivers is
  port (
    a : in  std_logic;
    b : in  std_logic;
    y : out std_logic
  );
end entity;

architecture sim of two_drivers is
begin

  y <= a;
  y <= b;

end architecture;
