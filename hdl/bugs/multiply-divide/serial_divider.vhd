library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity serial_divider is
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
    out_quotient : out std_logic_vector(WIDTH - 1 downto 0);
    out_remainder : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of serial_divider is
  signal busy, load, last : std_logic;
  signal count : integer range 0 to WIDTH - 1;
  signal b, remainder, quotient : unsigned(WIDTH - 1 downto 0);
  signal shifted, difference : unsigned(WIDTH downto 0);
  signal fits : std_logic;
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
  shifted    <= remainder & quotient(WIDTH - 1);
  difference <= shifted - ('0' & b);
  fits       <= '1' when shifted > ('0' & b) else '0';  -- BUG: an equal number fits too

  process (clk)
  begin
    if rising_edge(clk) then
      if load = '1' then
        b         <= unsigned(in_b);
        remainder <= (others => '0');
        quotient  <= unsigned(in_a);
      elsif busy = '1' then
        if fits = '1' then
          remainder <= difference(WIDTH - 1 downto 0);
        else
          remainder <= shifted(WIDTH - 1 downto 0);
        end if;
        quotient <= quotient(WIDTH - 2 downto 0) & fits;
      end if;
    end if;
  end process;

  out_quotient  <= std_logic_vector(quotient);
  out_remainder <= std_logic_vector(remainder);
  -- end:datapath


end architecture;
