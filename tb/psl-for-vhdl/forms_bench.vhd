library ieee;
use ieee.std_logic_1164.all;

-- Plays three strings of 0 and 1 into psl_forms, one character for each clock.
entity forms_bench is
  generic (
    A_BITS   : string;
    B_BITS   : string;
    RST_BITS : string
  );
end entity;

architecture sim of forms_bench is
  signal clk, rst, a, b : std_logic := '0';

  function bit_of(letter : character) return std_logic is
  begin
    if letter = '1' then
      return '1';
    end if;
    return '0';
  end function;
begin

  forms : entity work.psl_forms
    port map (
      clk => clk,
      rst => rst,
      a   => a,
      b   => b
    );

  play : process
  begin
    for i in 0 to A_BITS'length - 1 loop
      a   <= bit_of(A_BITS(A_BITS'left + i));
      b   <= bit_of(B_BITS(B_BITS'left + i));
      rst <= bit_of(RST_BITS(RST_BITS'left + i));
      wait for 5 ns;
      clk <= '1';
      wait for 5 ns;
      clk <= '0';
    end loop;
    wait;
  end process;

end architecture;
