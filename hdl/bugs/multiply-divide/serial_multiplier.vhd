library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity serial_multiplier is
  generic (
    WIDTH : integer range 2 to integer'high := 8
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

architecture rtl of serial_multiplier is
  signal busy, load, last : std_logic;
  signal count : integer range 0 to WIDTH - 1;
  signal a, high, low : unsigned(WIDTH - 1 downto 0);
  signal sum : unsigned(WIDTH downto 0);
begin

  -- listing:control
  in_ready <= not busy and not out_valid;
  load     <= in_valid and in_ready;
  last     <= '1' when count = WIDTH - 1 else '0';

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        busy      <= '0';
        out_valid <= '0';
      elsif load = '1' then
        busy <= '1';
      elsif busy = '1' and last = '1' then
        busy      <= '0';
        out_valid <= '1';
      elsif out_ready = '1' then
        out_valid <= '0';
      end if;
      if load = '1' then
        count <= 0;
      elsif busy = '1' and last = '0' then
        count <= count + 1;
      end if;
    end if;
  end process;
  -- end:control

  -- listing:datapath
  sum <= ('0' & high) + ('0' & a) when low(0) = '1' else ('0' & high);

  process (clk)
  begin
    if rising_edge(clk) then
      if load = '1' then
        a    <= unsigned(in_a);
        high <= (others => '0');
        low  <= unsigned(in_b);
      elsif busy = '1' then
        high <= '0' & sum(WIDTH - 1 downto 1);  -- BUG: the carry is lost
        low  <= sum(0) & low(WIDTH - 1 downto 1);
      end if;
    end if;
  end process;

  out_product <= std_logic_vector(high & low);
  -- end:datapath


end architecture;
