library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity encode8 is
  port (
    req   : in  std_logic_vector(7 downto 0);
    code  : out std_logic_vector(2 downto 0);
    valid : out std_logic
  );
end entity;

architecture rtl of encode8 is
begin

  process (all)
  begin
    code  <= "000";
    valid <= '0';
    -- counting down lets the lowest line win
    for i in 7 downto 0 loop
      if req(i) = '1' then
        code  <= std_logic_vector(to_unsigned(i, 3));
        valid <= '1';
      end if;
    end loop;
  end process;

end architecture;
