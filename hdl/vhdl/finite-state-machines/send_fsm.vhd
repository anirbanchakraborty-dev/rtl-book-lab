library ieee;
use ieee.std_logic_1164.all;

entity send_fsm is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    start : in  std_logic;
    last  : in  std_logic;
    load  : out std_logic;
    busy  : out std_logic
  );
end entity;

architecture rtl of send_fsm is
  type state_t is (IDLE, LOADING, SHIFTING);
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
    case state is
      when IDLE =>
        if start = '1' then
          next_state <= LOADING;
        end if;
      when LOADING =>
        next_state <= SHIFTING;
      when SHIFTING =>
        if last = '1' and start = '1' then
          next_state <= LOADING;
        elsif last = '1' then
          next_state <= IDLE;
        end if;
    end case;
  end process;

  load <= '1' when state = LOADING else '0';
  busy <= '0' when state = IDLE else '1';

end architecture;
