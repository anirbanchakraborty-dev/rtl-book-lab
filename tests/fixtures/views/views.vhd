library ieee;
use ieee.std_logic_1164.all;

package link_pkg is
  type link is record
    ask    : std_logic;
    answer : std_logic;
  end record;

  view asking of link is
    ask    : out;
    answer : in;
  end view;
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.link_pkg.all;

entity echo is
  port (
    clk : in std_logic;
    l   : view asking'converse of link
  );
end entity;

architecture rtl of echo is
begin
  process (clk)
  begin
    if rising_edge(clk) then
      l.answer <= l.ask;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use work.link_pkg.all;

entity views is
  port (
    clk : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic
  );
end entity;

architecture rtl of views is
  signal l : link;
begin
  l.ask <= d;
  q     <= l.answer;

  part : entity work.echo port map (clk => clk, l => l);
end architecture;
