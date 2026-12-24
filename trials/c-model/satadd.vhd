-- 8-bit unsigned adder that stops at 255.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity satadd is
  port (
    a, b : in  std_logic_vector(7 downto 0);
    y    : out std_logic_vector(7 downto 0)
  );
end entity;

architecture synth of satadd is
  signal sum : unsigned(8 downto 0);
begin
  sum <= resize(unsigned(a), 9) + resize(unsigned(b), 9);
  y <= x"FF" when sum(8) = '1' else std_logic_vector(sum(7 downto 0));
end architecture;
