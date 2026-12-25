library ieee;
use ieee.std_logic_1164.all;

-- Holds a step that is written in SystemVerilog.
entity holder is
  port (
    clk : in  std_logic;
    a   : in  std_logic_vector(3 downto 0);
    y   : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of holder is
  component step is
    generic (
      WIDTH : positive;
      STEP  : natural
    );
    port (
      clk : in  std_logic;
      a   : in  std_logic_vector(WIDTH - 1 downto 0);
      y   : out std_logic_vector(WIDTH - 1 downto 0)
    );
  end component;
begin
  inner : step
    generic map (WIDTH => 4, STEP => 3)
    port map (clk => clk, a => a, y => y);
end architecture;
