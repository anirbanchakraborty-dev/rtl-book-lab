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
  -- The planted fault: a later request replaces an earlier one, so the highest wins.
  process (all)
  begin
    grant <= (others => '0');
    for i in 0 to N - 1 loop
      if req(i) = '1' then
        grant    <= (others => '0');
        grant(i) <= '1';
      end if;
    end loop;
  end process;
  -- end:body

end architecture;
