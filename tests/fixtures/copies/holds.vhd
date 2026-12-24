library ieee;
use ieee.std_logic_1164.all;

entity hold is
  port (
    clk : in  std_logic;
    en  : in  std_logic;
    d   : in  std_logic_vector(3 downto 0);
    q   : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of hold is
  signal inner : std_logic_vector(3 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if en = '1' then
        inner <= d;
        q     <= inner;
      else
        q <= not inner;
      end if;
    end if;
  end process;

end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity holds is
  port (
    clk : in  std_logic;
    en  : in  std_logic;
    d   : in  std_logic_vector(7 downto 0);
    q   : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of holds is
begin

  g_copy : for i in 0 to 1 generate
    g_kind : if i < 2 generate
      part : entity work.hold
        port map (
          clk => clk,
          en  => en,
          d   => d(4 * i + 3 downto 4 * i),
          q   => q(4 * i + 3 downto 4 * i)
        );
    end generate;
  end generate;

end architecture;
