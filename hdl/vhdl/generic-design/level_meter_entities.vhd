library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.meter_types.all;

-- The level meter, built from two entities with a type as a generic.
entity level_meter_entities is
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

architecture rtl of level_meter_entities is
  signal offered  : reading_t;
  signal out_data : reading_t;
  signal leaves   : std_logic;
begin

  offered     <= (channel => in_channel, level => in_level);
  out_channel <= out_data.channel;
  out_level   <= out_data.level;
  leaves      <= out_valid and out_ready;

  -- listing:instances
  slice : entity work.register_slice
    generic map (
      payload_t => reading_t
    )
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => in_valid,
      in_ready  => in_ready,
      in_data   => offered,
      out_valid => out_valid,
      out_ready => out_ready,
      out_data  => out_data
    );

  holder : entity work.peak_hold
    generic map (
      value_t => level_t
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => leaves,
      value => out_data.level,
      seen  => seen,
      peak  => peak
    );
  -- end:instances

end architecture;
