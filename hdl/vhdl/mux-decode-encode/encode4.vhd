library ieee;
use ieee.std_logic_1164.all;

entity encode4 is
  port (
    req   : in  std_logic_vector(3 downto 0);
    code  : out std_logic_vector(1 downto 0);
    valid : out std_logic
  );
end entity;

architecture rtl of encode4 is
begin

  process (all)
  begin
    code  <= "00";
    valid <= '1';
    if req(3) = '1' then
      code <= "11";
    elsif req(2) = '1' then
      code <= "10";
    elsif req(1) = '1' then
      code <= "01";
    elsif req(0) = '1' then
      code <= "00";
    else
      valid <= '0';
    end if;
  end process;

end architecture;
