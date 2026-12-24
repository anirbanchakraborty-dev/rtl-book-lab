library ieee;
use ieee.std_logic_1164.all;

entity seconds60 is
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    tick   : in  std_logic;
    ones   : out std_logic_vector(3 downto 0);
    tens   : out std_logic_vector(2 downto 0);
    minute : out std_logic
  );
end entity;

architecture rtl of seconds60 is
  signal ten : std_logic;
  signal nine : std_logic;
begin

  nine <= '1' when ones = "1001" else '0';  -- fault: does not wait for the tick

  ones_digit : entity work.mod_counter
    generic map (
      MODULUS => 10
    )
    port map (
      clk   => clk,
      rst   => rst,
      en    => tick,
      count => ones,
      last  => ten
    );

  tens_digit : entity work.mod_counter
    generic map (
      MODULUS => 6
    )
    port map (
      clk   => clk,
      rst   => rst,
      en    => nine,
      count => tens,
      last  => minute
    );

end architecture;
