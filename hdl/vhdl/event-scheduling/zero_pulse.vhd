library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The output y is a XOR a, which is always 0. A counter looks for pulses on it.
entity zero_pulse is
  port (
    a    : in  std_logic;
    y    : out std_logic;
    seen : out std_logic_vector(7 downto 0)
  );
end entity;

architecture sim of zero_pulse is
  -- listing:body
  signal late  : std_logic;
  signal count : unsigned(7 downto 0) := (others => '0');
begin
  late <= a;
  y    <= a xor late;

  process (y)
  begin
    if rising_edge(y) then
      count <= count + 1;
    end if;
  end process;

  seen <= std_logic_vector(count);
  -- end:body
end architecture;
