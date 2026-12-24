library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fixed_arbiter is
  generic (
    N : positive := 4
  );
  port (
    req   : in  std_logic_vector(N - 1 downto 0);
    grant : out std_logic_vector(N - 1 downto 0)
  );
end entity;

architecture rtl of fixed_arbiter is
begin

  -- listing:body
  grant <= req and std_logic_vector(unsigned(not req) + 1);
  -- end:body

end architecture;
