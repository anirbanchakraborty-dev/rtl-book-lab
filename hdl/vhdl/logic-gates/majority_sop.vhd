library ieee;
use ieee.std_logic_1164.all;

entity majority_sop is
  port (
    a : in  std_logic;
    b : in  std_logic;
    c : in  std_logic;
    y : out std_logic
  );
end entity;

architecture rtl of majority_sop is
begin

  y <= (a and b) or (a and c) or (b and c);

end architecture;
