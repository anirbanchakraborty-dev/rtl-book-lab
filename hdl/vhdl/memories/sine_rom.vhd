library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity sine_rom is
  port (
    clk    : in  std_logic;
    angle  : in  std_logic_vector(7 downto 0);
    height : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of sine_rom is

  -- listing:file
  type heights_t is array (0 to 255) of std_logic_vector(7 downto 0);

  impure function read_heights return heights_t is
    file source       : text open read_mode is "sine.hex";
    variable one_line : line;
    variable result   : heights_t;
  begin
    for i in result'range loop
      readline(source, one_line);
      hread(one_line, result(i));
    end loop;
    return result;
  end function;

  constant HEIGHTS : heights_t := read_heights;
  -- end:file

begin

  -- listing:body
  process (clk)
  begin
    if rising_edge(clk) then
      height <= HEIGHTS(to_integer(unsigned(angle)));
    end if;
  end process;
  -- end:body

end architecture;
