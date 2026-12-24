library ieee;
use ieee.std_logic_1164.all;

entity decode3 is
  port (
    sel : in  std_logic_vector(1 downto 0);
    y   : out std_logic_vector(2 downto 0)
  );
end entity;

architecture rtl of decode3 is
begin

  process (all)
  begin
    case sel is
      when "00" => y <= "001";
      when "01" => y <= "010";
      when "10" => y <= "100";
      when others => y <= "000";
    end case;
  end process;

end architecture;
