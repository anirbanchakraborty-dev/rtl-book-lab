library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package model is
  function plus_one_model (x : integer) return integer;
  attribute foreign of plus_one_model : function is "VHPIDIRECT ./model.so plus_one_model";
end package;

package body model is
  function plus_one_model (x : integer) return integer is
  begin
    report "the C function was not called" severity failure;
    return 0;
  end function;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.model.all;

entity plus_one_c_bench is
end entity;

architecture sim of plus_one_c_bench is
  signal a, y : unsigned(3 downto 0) := (others => '0');
begin
  dut : entity work.plus_one port map (a => a, y => y);

  process
  begin
    for i in 0 to 14 loop
      a <= to_unsigned(i, 4);
      wait for 1 ns;
      assert y = plus_one_model(i) report "wrong sum" severity failure;
    end loop;
    report "pass";
    wait;
  end process;
end architecture;
