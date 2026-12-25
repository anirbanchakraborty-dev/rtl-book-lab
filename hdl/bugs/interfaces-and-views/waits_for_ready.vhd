library ieee;
use ieee.std_logic_1164.all;
use work.stream_pkg.all;

-- A skid buffer: two places for a word, and no path from ready to ready.
entity skid_stage is
  port (
    clk        : in   std_logic;
    rst        : in   std_logic;
    upstream   : view sink of stream;
    downstream : view source of stream
  );
end entity;

architecture rtl of skid_stage is
  signal full       : std_logic;
  signal word       : std_logic_vector(upstream.data'range);
  signal spare_full : std_logic;
  signal spare      : std_logic_vector(upstream.data'range);
  signal move       : std_logic;
begin

  -- listing:body
  upstream.ready   <= not spare_full;
  downstream.valid <= full and downstream.ready;
  downstream.data  <= word;
  move             <= not full or downstream.ready;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        full       <= '0';
        spare_full <= '0';
      elsif move = '1' then
        full       <= spare_full or upstream.valid;
        spare_full <= '0';
      elsif upstream.valid = '1' then
        spare_full <= '1';
      end if;
      if move = '1' then
        if spare_full = '1' then
          word <= spare;
        else
          word <= upstream.data;
        end if;
      end if;
      if spare_full = '0' then
        spare <= upstream.data;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
