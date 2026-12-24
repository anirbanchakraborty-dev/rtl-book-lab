library ieee;
use ieee.std_logic_1164.all;

entity gcd is
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    start  : in  std_logic;
    a_in   : in  std_logic_vector(7 downto 0);
    b_in   : in  std_logic_vector(7 downto 0);
    result : out std_logic_vector(7 downto 0);
    done   : out std_logic
  );
end entity;

architecture rtl of gcd is
  signal load, swap, subtract : std_logic;
  signal a_less, b_zero : std_logic;
begin

  control : entity work.gcd_control
    port map (
      clk      => clk,
      rst      => rst,
      start    => start,
      a_less   => a_less,
      b_zero   => b_zero,
      load     => load,
      swap     => swap,
      subtract => subtract,
      done     => done
    );

  datapath : entity work.gcd_datapath
    port map (
      clk      => clk,
      load     => load,
      swap     => swap,
      subtract => subtract,
      a_in     => a_in,
      b_in     => b_in,
      a        => result,
      a_less   => a_less,
      b_zero   => b_zero
    );

end architecture;
