library ieee;
use ieee.std_logic_1164.all;

entity send8 is
  port (
    clk  : in  std_logic;
    load : in  std_logic;
    data : in  std_logic_vector(7 downto 0);
    sout : out std_logic
  );
end entity;

architecture rtl of send8 is
  signal bits : std_logic_vector(7 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if load = '1' then
        bits <= data;
      else
        bits <= bits(6 downto 0) & '0';
      end if;
    end if;
  end process;

  sout <= bits(7);

end architecture;
