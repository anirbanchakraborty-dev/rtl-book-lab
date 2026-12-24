library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity widen is
  port (
    x        : in  std_logic_vector(3 downto 0);
    zero_ext : out std_logic_vector(7 downto 0);
    sign_ext : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of widen is
begin

  zero_ext <= std_logic_vector(resize(unsigned(x), 8));
  sign_ext <= std_logic_vector(resize(signed(x), 8));

end architecture;
