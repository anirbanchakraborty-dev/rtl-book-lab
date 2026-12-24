library ieee;
use ieee.std_logic_1164.all;

entity majority_nand is
  port (
    a : in  std_logic;
    b : in  std_logic;
    c : in  std_logic;
    y : out std_logic
  );
end entity;

architecture rtl of majority_nand is
  signal ab_n, ac_n, bc_n : std_logic;
begin

  ab_n <= a nand b;
  ac_n <= a nand c;
  bc_n <= b nand c;
  y    <= not (ab_n and ac_n and bc_n);

end architecture;
