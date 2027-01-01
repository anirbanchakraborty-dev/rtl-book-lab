-- Sends a byte as a start bit, eight data bits with the lowest first, and a stop bit.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart_tx is
  port (
    clk      : in  std_logic;
    rst      : in  std_logic;
    tick     : in  std_logic;
    in_valid : in  std_logic;
    in_ready : out std_logic;
    in_data  : in  std_logic_vector(7 downto 0);
    busy     : out std_logic;
    tx       : out std_logic
  );
end entity;

architecture rtl of uart_tx is
  -- listing:body
  -- Flip-flops of an FPGA start at 0 and a quiet line is 1, so they hold the opposite of the frame.
  signal opposite    : std_logic_vector(9 downto 0);
  signal left, phase : unsigned(3 downto 0);
  signal bit_over    : std_logic;
begin

  bit_over <= '1' when phase = 15 else '0';
  busy     <= '1' when left /= 0 else '0';
  in_ready <= tick when left = 0 or (left = 1 and bit_over = '1') else '0';
  tx       <= not opposite(0);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        opposite <= (others => '0');
        left     <= (others => '0');
        phase    <= (others => '0');
      elsif in_valid = '1' and in_ready = '1' then
        opposite <= not ('1' & in_data & '0');
        left     <= to_unsigned(10, 4);
        phase    <= (others => '0');
      elsif tick = '1' and busy = '1' then
        phase <= phase + 1;
        if bit_over = '1' then
          opposite <= '0' & opposite(9 downto 1);
          left     <= left - 1;
        end if;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
