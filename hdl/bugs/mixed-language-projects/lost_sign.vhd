library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Planted bug: the level is compared as a number without a sign.
entity reading_queue is
  port (
    clk         : in  std_logic;
    rst         : in  std_logic;
    in_valid    : in  std_logic;
    in_ready    : out std_logic;
    in_channel  : in  std_logic_vector(1 downto 0);
    in_level    : in  signed(7 downto 0);
    out_valid   : out std_logic;
    out_ready   : in  std_logic;
    out_channel : out std_logic_vector(1 downto 0);
    out_level   : out signed(7 downto 0);
    out_alarm   : out std_logic;
    waiting     : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of reading_queue is

  -- listing:types
  type reading_t is record
    channel : std_logic_vector(1 downto 0);
    level   : signed(7 downto 0);
  end record;

  function to_bits (reading : reading_t) return std_logic_vector is
  begin
    return reading.channel & std_logic_vector(reading.level);
  end function;

  function to_reading (bits : std_logic_vector(9 downto 0)) return reading_t is
  begin
    return (channel => bits(9 downto 8), level => signed(bits(7 downto 0)));
  end function;
  -- end:types

  -- listing:component
  component fifo is
    generic (
      ADDR_BITS : positive;
      WIDTH     : positive
    );
    port (
      clk       : in  std_logic;
      rst       : in  std_logic;
      in_valid  : in  std_logic;
      in_ready  : out std_logic;
      in_data   : in  std_logic_vector(WIDTH - 1 downto 0);
      out_valid : out std_logic;
      out_ready : in  std_logic;
      out_data  : out std_logic_vector(WIDTH - 1 downto 0);
      count     : out unsigned(ADDR_BITS downto 0)
    );
  end component;
  -- end:component

  constant LIMIT : signed(7 downto 0) := to_signed(100, 8);

  signal in_reading, out_reading : reading_t;
  signal in_bits, out_bits       : std_logic_vector(9 downto 0);

begin

  -- listing:body
  in_reading <= (channel => in_channel, level => in_level);
  in_bits    <= to_bits(in_reading);

  store : fifo
    generic map (ADDR_BITS => 3, WIDTH => 10)
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => in_valid,
      in_ready  => in_ready,
      in_data   => in_bits,
      out_valid => out_valid,
      out_ready => out_ready,
      out_data  => out_bits,
      std_logic_vector(count) => waiting
    );

  out_reading <= to_reading(out_bits);
  out_channel <= out_reading.channel;
  out_level   <= out_reading.level;
  out_alarm   <= '1' when out_valid = '1' and unsigned(out_reading.level) > unsigned(LIMIT) else '0';
  -- end:body

end architecture;
