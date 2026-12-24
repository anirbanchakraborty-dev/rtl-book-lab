library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity squares is
  port (
    clk    : in  std_ulogic;
    number : in  std_ulogic_vector(7 downto 0);
    square : out std_ulogic_vector(15 downto 0)
  );
end entity;

architecture rtl of squares is

  type rows_t is array (0 to 255) of std_ulogic_vector(15 downto 0);

  impure function read_rows return rows_t is
    file source : text open read_mode is "squares.hex";
    variable one_line : line;
    variable rows     : rows_t;
  begin
    for i in rows'range loop
      readline(source, one_line);
      hread(one_line, rows(i));
    end loop;
    return rows;
  end function;

  constant ROWS : rows_t := read_rows;

  signal asked : std_ulogic_vector(7 downto 0);

begin

  process (clk)
  begin
    if rising_edge(clk) then
      asked  <= number;
      square <= ROWS(to_integer(unsigned(asked)));
    end if;
  end process;

end architecture;
