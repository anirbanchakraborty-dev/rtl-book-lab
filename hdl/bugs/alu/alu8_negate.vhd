library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu8 is
  port (
    op       : in  std_logic_vector(3 downto 0);
    a        : in  std_logic_vector(7 downto 0);
    b        : in  std_logic_vector(7 downto 0);
    result   : out std_logic_vector(7 downto 0);
    zero     : out std_logic;
    negative : out std_logic;
    carry    : out std_logic;
    overflow : out std_logic
  );
end entity;

architecture rtl of alu8 is
  -- listing:codes
  constant OP_ADD  : std_logic_vector(3 downto 0) := "0000";
  constant OP_SUB  : std_logic_vector(3 downto 0) := "0001";
  constant OP_AND  : std_logic_vector(3 downto 0) := "0010";
  constant OP_OR   : std_logic_vector(3 downto 0) := "0011";
  constant OP_XOR  : std_logic_vector(3 downto 0) := "0100";
  constant OP_SLL  : std_logic_vector(3 downto 0) := "0101";
  constant OP_SRL  : std_logic_vector(3 downto 0) := "0110";
  constant OP_SRA  : std_logic_vector(3 downto 0) := "0111";
  constant OP_SLT  : std_logic_vector(3 downto 0) := "1000";
  constant OP_SLTU : std_logic_vector(3 downto 0) := "1001";
  -- end:codes
  signal subtract   : std_logic;
  signal operand    : std_logic_vector(7 downto 0);
  signal total      : unsigned(8 downto 0);
  signal overflowed : std_logic;
  signal distance   : natural range 0 to 7;
  signal answer     : std_logic_vector(7 downto 0);
begin

  -- listing:adder
  subtract   <= '0' when op = OP_ADD else '1';
  operand    <= std_logic_vector(unsigned(not b) + 1) when subtract = '1' else b;
  total      <= ('0' & unsigned(a)) + ('0' & unsigned(operand));
  overflowed <= '1' when a(7) = operand(7) and total(7) /= a(7) else '0';
  -- end:adder

  distance <= to_integer(unsigned(b(2 downto 0)));

  -- listing:choose
  process (all)
  begin
    answer   <= (others => '0');
    carry    <= '0';
    overflow <= '0';
    case op is
      when OP_ADD | OP_SUB =>
        answer   <= std_logic_vector(total(7 downto 0));
        carry    <= total(8);
        overflow <= overflowed;
      when OP_AND  => answer <= a and b;
      when OP_OR   => answer <= a or b;
      when OP_XOR  => answer <= a xor b;
      when OP_SLL  => answer <= std_logic_vector(shift_left(unsigned(a), distance));
      when OP_SRL  => answer <= std_logic_vector(shift_right(unsigned(a), distance));
      when OP_SRA  => answer <= std_logic_vector(shift_right(signed(a), distance));
      when OP_SLT  => answer(0) <= total(7) xor overflowed;
      when OP_SLTU => answer(0) <= not total(8);
      when others  => null;
    end case;
  end process;
  -- end:choose

  result   <= answer;
  zero     <= '1' when answer = "00000000" else '0';
  negative <= answer(7);

end architecture;
