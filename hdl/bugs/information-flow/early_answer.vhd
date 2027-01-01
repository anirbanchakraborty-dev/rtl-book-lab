-- Planted bug: the lock answers as soon as a digit is wrong, so the time of the answer tells which one.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity lock is
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    code   : in  std_logic_vector(15 downto 0);  -- the secret, four digits of four bits
    start  : in  std_logic;
    guess  : in  std_logic_vector(15 downto 0);
    busy   : out std_logic;
    done   : out std_logic;
    opened : out std_logic
  );
end entity;

architecture rtl of lock is

  -- listing:body
  signal tried          : std_logic_vector(15 downto 0);
  signal digit          : unsigned(1 downto 0);
  signal wrong, differs : std_logic;

begin

  differs <= '1' when tried(4 * to_integer(digit) + 3 downto 4 * to_integer(digit))
                      /= code(4 * to_integer(digit) + 3 downto 4 * to_integer(digit)) else '0';

  process (clk)
  begin
    if rising_edge(clk) then
      done   <= '0';
      opened <= '0';
      if rst = '1' then
        busy  <= '0';
        digit <= (others => '0');
        wrong <= '0';
        tried <= (others => '0');
      elsif busy = '0' then
        if start = '1' then
          busy  <= '1';
          digit <= (others => '0');
          wrong <= '0';
          tried <= guess;
        end if;
      else
        wrong <= wrong or differs;
        digit <= digit + 1;
        if digit = 3 or differs = '1' then
          busy   <= '0';
          done   <= '1';
          opened <= not (wrong or differs);
        end if;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
