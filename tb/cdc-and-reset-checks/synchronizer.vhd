-- For simulation only: a synchronizer whose first register is in doubt when `d` has just changed.
library ieee;
use ieee.std_logic_1164.all;
use ieee.math_real.all;

entity synchronizer is
  generic (
    STAGES : integer range 2 to integer'high := 2
  );
  port (
    clk : in  std_logic;
    rst : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic
  );
end entity;

-- listing:doubt
architecture in_doubt of synchronizer is
  constant WINDOW : time := 2 ns;

  -- Each instance gets a seed of its own, made from its place in the design.
  function seed_of (name : string) return positive is
    variable seed : positive := 7;
  begin
    for i in name'range loop
      seed := (seed * 31 + character'pos(name(i))) mod 1_000_003 + 1;
    end loop;
    return seed;
  end function;

  signal chain : std_logic_vector(STAGES downto 1);
begin

  process (clk)
    variable first  : positive := seed_of(synchronizer'path_name);
    variable second : positive := 1;
    variable coin   : real;
    variable taken  : std_logic;
  begin
    if rising_edge(clk) then
      uniform(first, second, coin);
      taken := d;
      if d'last_event < WINDOW and coin < 0.5 then
        taken := d'last_value;
      end if;
      if rst then
        chain <= (others => '0');
      else
        chain <= chain(STAGES - 1 downto 1) & taken;
      end if;
    end if;
  end process;

  q <= chain(STAGES);

end architecture;
-- end:doubt
