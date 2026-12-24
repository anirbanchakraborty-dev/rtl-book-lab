library ieee;
use ieee.std_logic_1164.all;

entity mux4 is
  port (
    d   : in  std_logic_vector(3 downto 0);
    sel : in  std_logic_vector(1 downto 0);
    y   : out std_logic
  );
end entity;

architecture rtl of mux4 is
begin

  process (all)
  begin
    case sel is
      when "00"   => y <= d(0);
      when "01"   => y <= d(1);
      when "10"   => y <= d(2);
      when others => null;  -- no value for y, so y keeps its old one
    end case;
  end process;

end architecture;
