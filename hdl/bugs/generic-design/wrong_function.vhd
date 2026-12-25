library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.meter_types.all;

-- FAULT: ">" stands where the package asks for "<".
-- Passes on readings from several channels, and holds the largest level that has left.
entity level_meter is
  port (
    clk         : in  std_logic;
    rst         : in  std_logic;
    in_valid    : in  std_logic;
    in_ready    : out std_logic;
    in_channel  : in  unsigned(3 downto 0);
    in_level    : in  signed(7 downto 0);
    out_valid   : out std_logic;
    out_ready   : in  std_logic;
    out_channel : out unsigned(3 downto 0);
    out_level   : out signed(7 downto 0);
    seen        : out std_logic;
    peak        : out signed(7 downto 0)
  );
end entity;

architecture rtl of level_meter is
  -- listing:packages
  package reading_slice is new work.slice_pkg generic map (payload_t => reading_t);
  package level_peak is new work.peak_pkg generic map (value_t => level_t, "<" => ">");

  signal slice  : reading_slice.slice_t;
  signal holder : level_peak.peak_t;
  -- end:packages
  signal offered : reading_t;
  signal leaves  : std_logic;
begin

  offered     <= (channel => in_channel, level => in_level);
  out_valid   <= slice.full;
  out_channel <= slice.word.channel;
  out_level   <= slice.word.level;
  seen        <= holder.seen;
  peak        <= holder.value;

  -- listing:body
  in_ready <= reading_slice.can_take(slice, out_ready);
  leaves   <= slice.full and out_ready;

  process (clk)
  begin
    if rising_edge(clk) then
      slice  <= reading_slice.next_slice(slice, in_valid, offered, out_ready);
      holder <= level_peak.next_peak(holder, leaves, slice.word.level);
      if rst then
        slice.full  <= '0';
        holder.seen <= '0';
      end if;
    end if;
  end process;
  -- end:body

end architecture;
