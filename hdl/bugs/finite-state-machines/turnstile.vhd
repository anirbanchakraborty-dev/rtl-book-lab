library ieee;
use ieee.std_logic_1164.all;

entity turnstile is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    coin      : in  std_logic;
    push      : in  std_logic;
    gate_open : out std_logic
  );
end entity;

architecture rtl of turnstile is
  type state_t is (LOCKED, UNLOCKED);
  signal state, next_state : state_t;
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        state <= LOCKED;
      else
        state <= next_state;
      end if;
    end if;
  end process;

  process (all)
  begin
    next_state <= state;
    case state is
      when LOCKED =>
        if coin = '1' or push = '1' then
          next_state <= UNLOCKED;
        end if;
      when UNLOCKED =>
        if push = '1' then
          next_state <= LOCKED;
        end if;
    end case;
  end process;

  gate_open <= '1' when state = UNLOCKED else '0';

end architecture;
