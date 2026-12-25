library ieee;
use ieee.std_logic_1164.all;

-- Keeps the largest value since the reset. The function "<" decides how two values are compared.
entity peak_hold is
  -- listing:generics
  generic (
    type value_t;
    function "<" (a, b : value_t) return boolean is <>
  );
  -- end:generics
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    valid : in  std_logic;
    value : in  value_t;
    seen  : out std_logic;
    peak  : out value_t
  );
end entity;

architecture rtl of peak_hold is
begin

  -- listing:body
  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        seen <= '0';
      elsif valid then
        seen <= '1';
      end if;
      if valid = '1' and (seen = '0' or peak < value) then
        peak <= value;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
