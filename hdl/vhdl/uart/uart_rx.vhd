-- Receives a byte: finds the start bit, then looks at the middle of every bit.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart_rx is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    tick      : in  std_logic;
    rx        : in  std_logic;
    out_valid : out std_logic;
    out_data  : out std_logic_vector(7 downto 0);
    out_error : out std_logic
  );
end entity;

architecture rtl of uart_rx is
  type state_t is (IDLE, START, DATA, STOP, RECOVER);
  signal state       : state_t;
  signal low, middle : std_logic;
  signal phase       : unsigned(3 downto 0);
  signal index       : unsigned(2 downto 0);
begin

  -- listing:line
  -- The synchronizer starts at 0 and a quiet line is 1, so it carries the opposite of the line.
  line : entity work.synchronizer
    port map (clk => clk, rst => rst, d => not rx, q => low);
  -- end:line

  -- listing:states
  middle <= '1' when phase = 15 or (state = START and phase = 6) else '0';

  process (clk)
  begin
    if rising_edge(clk) then
      out_valid <= '0';
      if rst = '1' then
        state     <= IDLE;
        phase     <= (others => '0');
        index     <= (others => '0');
        out_data  <= (others => '0');
        out_error <= '0';
      elsif tick = '1' then
        phase <= phase + 1;
        if middle = '1' or state = IDLE then
          phase <= (others => '0');
        end if;
        case state is
          when IDLE =>
            if low = '1' then
              state <= START;
            end if;
          when START =>
            if middle = '1' then
              state <= DATA when low = '1' else IDLE;
            end if;
          when DATA =>
            if middle = '1' then
              out_data <= not low & out_data(7 downto 1);
              index    <= index + 1;
              if index = 7 then
                state <= STOP;
              end if;
            end if;
          when STOP =>
            if middle = '1' then
              out_valid <= '1';
              out_error <= low;
              state     <= RECOVER when low = '1' else IDLE;
            end if;
          when others =>  -- RECOVER
            if low = '0' then
              state <= IDLE;
            end if;
        end case;
      end if;
    end if;
  end process;
  -- end:states

end architecture;
