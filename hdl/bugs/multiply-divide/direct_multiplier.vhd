library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity direct_multiplier is
  generic (
    WIDTH : integer range 1 to integer'high := 8
  );
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_a      : in  std_logic_vector(WIDTH - 1 downto 0);
    in_b      : in  std_logic_vector(WIDTH - 1 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_product : out std_logic_vector(2 * WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of direct_multiplier is
begin

  -- listing:body
  in_ready <= not out_valid or out_ready;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        out_valid <= '0';
      elsif in_ready = '1' then
        out_valid <= in_valid;
      end if;
      if in_ready = '1' then
        out_product <= std_logic_vector(resize(resize(unsigned(in_a) * unsigned(in_b), WIDTH), 2 * WIDTH));  -- BUG: the upper half is lost
      end if;
    end if;
  end process;
  -- end:body


end architecture;
