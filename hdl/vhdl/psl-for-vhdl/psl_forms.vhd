library ieee;
use ieee.std_logic_1164.all;

-- Rules about a and b in PSL. compare_forms.py checks at which clocks a simulator reports each of them.
entity psl_forms is
  port (
    clk : in std_logic;
    rst : in std_logic;
    a   : in std_logic;
    b   : in std_logic
  );
end entity;

architecture sim of psl_forms is
  default clock is rising_edge(clk);
begin

  -- listing:forms
  next_clock   : assert always (a -> next (b)) report "next_clock";
  three_later  : assert always (a -> next[3] (b)) report "three_later";
  twice        : assert always ({a} |=> {b[*2]}) report "twice";
  first_b      : assert always ({a; b[->1]} |=> {a}) report "first_b";
  never_aab    : assert never {a; a; b} report "never_aab";
  next_reset   : assert always ((a -> next[2] (b)) abort rst) report "next_reset";

  within_three : assert always ({a} |=> {true[*0 to 2]; b}) report "within_three";
  either_gap   : assert always ({a; true[*0 to 1]; b} |=> {a}) report "either_gap";
  until_too    : assert always (a -> (a until_ b)) report "until_too";
  twice_reset  : assert always (({a} |=> {b[*2]}) abort rst) report "twice_reset";
  -- end:forms

  -- listing:again
  within_three_again : assert always ({a; (not b)[*2]} |=> {b}) report "within_three_again";

  short_gap : assert always ({a; b} |=> {a}) report "either_gap_again";
  long_gap  : assert always ({a; true; b} |=> {a}) report "either_gap_again";

  until_too_again : assert always ((a and not b) -> next (a)) report "until_too_again";

  first_reset  : assert always ((a -> next (b)) abort rst) report "twice_reset_again";
  second_reset : assert always ((a -> next (b -> next (b))) abort rst) report "twice_reset_again";
  -- end:again

end architecture;
