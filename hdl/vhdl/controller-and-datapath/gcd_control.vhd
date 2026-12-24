library ieee;
use ieee.std_logic_1164.all;

entity gcd_control is
  port (
    clk      : in  std_logic;
    rst      : in  std_logic;
    start    : in  std_logic;
    a_less   : in  std_logic;
    b_zero   : in  std_logic;
    load     : out std_logic;
    swap     : out std_logic;
    subtract : out std_logic;
    done     : out std_logic
  );
end entity;

architecture rtl of gcd_control is
  type state_t is (IDLE, RUN, FINISHED);
  signal state, next_state : state_t;
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        state <= IDLE;
      else
        state <= next_state;
      end if;
    end if;
  end process;

  process (all)
  begin
    next_state <= state;
    load       <= '0';
    swap       <= '0';
    subtract   <= '0';
    case state is
      when IDLE =>
        if start = '1' then
          load       <= '1';
          next_state <= RUN;
        end if;
      when RUN =>
        if b_zero = '1' then
          next_state <= FINISHED;
        elsif a_less = '1' then
          swap <= '1';
        else
          subtract <= '1';
        end if;
      when FINISHED =>
        next_state <= IDLE;
    end case;
  end process;

  done <= '1' when state = FINISHED else '0';

end architecture;
