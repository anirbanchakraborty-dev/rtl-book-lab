-- The planted fault: the counter rests for one clock after each result and after a reset.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ones_in_place is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(7 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of ones_in_place is
  -- listing:body
  signal place  : unsigned(2 downto 0);
  signal count  : unsigned(3 downto 0);
  signal rested : std_logic;
begin

  in_ready <= '1' when place = 7 else '0';
  out_data <= std_logic_vector(count);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        place     <= (others => '0');
        rested    <= '0';
        out_valid <= '0';
        count     <= (others => '0');
      elsif out_valid then
        if out_ready then
          out_valid <= '0';
          count     <= (others => '0');
          rested    <= '0';
        end if;
      elsif not rested then
        rested <= '1';
      elsif in_valid then
        place     <= place + 1;
        out_valid <= in_ready;
        if in_data(to_integer(place)) then
          count <= count + 1;
        end if;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
