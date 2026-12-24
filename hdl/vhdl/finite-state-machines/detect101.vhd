library ieee;
use ieee.std_logic_1164.all;

entity detect101 is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    din   : in  std_logic;
    found : out std_logic
  );
end entity;

architecture rtl of detect101 is
  type state_t is (NONE, GOT1, GOT10, GOT101);
  signal state, next_state : state_t;
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        state <= NONE;
      else
        state <= next_state;
      end if;
    end if;
  end process;

  process (all)
  begin
    next_state <= state;
    case state is
      when NONE =>
        if din = '1' then
          next_state <= GOT1;
        end if;
      when GOT1 =>
        if din = '0' then
          next_state <= GOT10;
        end if;
      when GOT10 =>
        if din = '1' then
          next_state <= GOT101;
        else
          next_state <= NONE;
        end if;
      when GOT101 =>
        if din = '1' then
          next_state <= GOT1;
        else
          next_state <= GOT10;
        end if;
    end case;
  end process;

  found <= '1' when state = GOT101 else '0';

end architecture;
