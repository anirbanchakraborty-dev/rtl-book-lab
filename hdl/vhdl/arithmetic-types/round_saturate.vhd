library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- From 14 fraction bits to 7, rounded to the nearest and held at the limits.
entity round_saturate is
  port (
    value : in  std_logic_vector(19 downto 0);
    y     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of round_saturate is
  -- listing:body
  signal raised : signed(20 downto 0);
  signal near   : signed(13 downto 0);
begin
  raised <= resize(signed(value), 21) + 64;
  near   <= raised(20 downto 7);

  process (all)
  begin
    if near > 127 then
      y <= x"7F";
    elsif near < -128 then
      y <= x"80";
    else
      y <= std_logic_vector(near(7 downto 0));
    end if;
  end process;
  -- end:body
end architecture;
