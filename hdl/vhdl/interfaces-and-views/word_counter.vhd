library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.stream_pkg.all;

-- Counts the words that cross a link, without touching the link.
entity word_counter is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    link  : in  stream;
    count : out unsigned(7 downto 0)
  );
end entity;

architecture rtl of word_counter is
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        count <= (others => '0');
      elsif link.valid = '1' and link.ready = '1' then
        count <= count + 1;
      end if;
    end if;
  end process;
end architecture;
