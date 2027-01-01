-- The CRC-32 of a message, one byte in each clock cycle. `crc` belongs to the bytes so far.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity crc32 is
  port (
    clk      : in  std_logic;
    rst      : in  std_logic;
    start    : in  std_logic;
    in_valid : in  std_logic;
    in_byte  : in  unsigned(7 downto 0);
    crc      : out unsigned(31 downto 0)
  );
end entity;

architecture rtl of crc32 is
  -- listing:body
  constant ALL_ONES : unsigned(31 downto 0) := (others => '1');

  signal state, from : unsigned(31 downto 0);

  function after_byte (value : unsigned(31 downto 0); data : unsigned(7 downto 0)) return unsigned is
    variable rest : unsigned(31 downto 0);
  begin
    rest := value xor resize(data, 32);
    for i in 0 to 7 loop
      if rest(0) = '1' then
        rest := shift_right(rest, 1) xor x"edb88320";
      else
        rest := shift_right(rest, 1);
      end if;
    end loop;
    return rest;
  end function;

begin

  from <= ALL_ONES when start = '1' else state;
  crc  <= not state;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        state <= ALL_ONES;
      elsif in_valid = '1' then
        state <= after_byte(from, in_byte);
      else
        state <= from;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
