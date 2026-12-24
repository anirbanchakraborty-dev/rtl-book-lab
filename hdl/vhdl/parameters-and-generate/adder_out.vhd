library ieee;
use ieee.std_logic_1164.all;

entity adder_out is
  generic (
    WIDTH      : positive             := 8;
    OUTPUT_REG : natural range 0 to 1 := 1
  );
  port (
    clk   : in  std_logic;
    a     : in  std_logic_vector(WIDTH - 1 downto 0);
    b     : in  std_logic_vector(WIDTH - 1 downto 0);
    total : out std_logic_vector(WIDTH downto 0)
  );
end entity;

architecture rtl of adder_out is
  signal result : std_logic_vector(WIDTH downto 0);
begin

  add : entity work.adder_n
    generic map (
      WIDTH => WIDTH
    )
    port map (
      a    => a,
      b    => b,
      cin  => '0',
      sum  => result(WIDTH - 1 downto 0),
      cout => result(WIDTH)
    );

  g_output : if OUTPUT_REG = 1 generate
    process (clk)
    begin
      if rising_edge(clk) then
        total <= result;
      end if;
    end process;
  else generate
    total <= result;
  end generate;

end architecture;
