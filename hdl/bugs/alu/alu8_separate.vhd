library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu8_separate is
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

architecture rtl of alu8_separate is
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
  signal sum        : unsigned(8 downto 0);
  signal difference : unsigned(8 downto 0);
  signal distance   : natural range 0 to 7;
  signal answer     : std_logic_vector(7 downto 0);
begin

  sum        <= ('0' & unsigned(a)) + ('0' & unsigned(b));
  difference <= ('0' & unsigned(a)) - ('0' & unsigned(b));
  distance   <= to_integer(unsigned(b(2 downto 0)));

  -- listing:choose
  process (all)
  begin
    answer   <= (others => '0');
    carry    <= '0';
    overflow <= '0';
    case op is
      when OP_ADD =>
        answer <= std_logic_vector(sum(7 downto 0));
        carry  <= sum(8);
        if a(7) = b(7) and sum(7) /= a(7) then
          overflow <= '1';
        end if;
      when OP_SUB =>
        answer <= std_logic_vector(difference(7 downto 0));
        carry  <= not difference(8);
        if a(7) /= b(7) and difference(7) /= a(7) then
          overflow <= '1';
        end if;
      when OP_AND => answer <= a and b;
      when OP_OR  => answer <= a or b;
      when OP_XOR => answer <= a xor b;
      when OP_SLL => answer <= std_logic_vector(shift_left(unsigned(a), to_integer(unsigned(b))));
      when OP_SRL => answer <= std_logic_vector(shift_right(unsigned(a), distance));
      when OP_SRA => answer <= std_logic_vector(shift_right(signed(a), distance));
      when OP_SLT =>
        if signed(a) < signed(b) then
          answer(0) <= '1';
        end if;
      when OP_SLTU =>
        if unsigned(a) < unsigned(b) then
          answer(0) <= '1';
        end if;
      when others => null;
    end case;
  end process;
  -- end:choose

  result   <= answer;
  zero     <= '1' when answer = "00000000" else '0';
  negative <= answer(7);

end architecture;
