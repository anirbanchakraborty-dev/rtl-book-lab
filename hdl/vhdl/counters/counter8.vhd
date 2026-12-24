library ieee;
use ieee.std_logic_1164.all;

entity counter8 is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    en    : in  std_logic;
    count : out std_logic_vector(7 downto 0);
    carry : out std_logic
  );
end entity;

architecture rtl of counter8 is
  signal low_carry : std_logic;
begin

  low : entity work.counter4
    port map (
      clk   => clk,
      rst   => rst,
      en    => en,
      count => count(3 downto 0),
      carry => low_carry
    );

  high : entity work.counter4
    port map (
      clk   => clk,
      rst   => rst,
      en    => low_carry,
      count => count(7 downto 4),
      carry => carry
    );

end architecture;
