library ieee;
use ieee.std_logic_1164.all;

entity follow is
  generic (
    type item_t
  );
  port (
    a : in  item_t;
    y : out item_t
  );
end entity;

architecture rtl of follow is
begin
  y <= a;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity any_type is
  port (
    a : in  std_logic;
    y : out std_logic
  );
end entity;

architecture rtl of any_type is
begin
  wire : entity work.follow
    generic map (
      item_t => std_logic
    )
    port map (
      a => a,
      y => y
    );
end architecture;
