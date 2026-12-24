library ieee;
use ieee.std_logic_1164.all;

entity sr_latch is
  port (
    s   : in  std_logic;
    r   : in  std_logic;
    q   : out std_logic;
    q_n : out std_logic
  );
end entity;

architecture rtl of sr_latch is
begin

  q   <= r nor q_n;
  q_n <= s nor q;

end architecture;
