-- Three parts that several processes of a testbench share: an error counter, random numbers and a queue of words.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

package shared_parts is
  subtype byte is std_logic_vector(7 downto 0);

  -- listing:counter
  type error_counter is protected
    procedure add(message : string);
    impure function count return natural;
  end protected;
  -- end:counter

  -- listing:random
  type random_source is protected
    procedure start(seed : positive);
    impure function number(low, high : integer) return integer;
    impure function word return byte;
  end protected;
  -- end:random

  -- listing:queue
  type word_queue is protected
    procedure push(word : byte);
    procedure pop(word : out byte);
    impure function length return natural;
  end protected;
  -- end:queue
end package;

package body shared_parts is
  -- listing:counter_body
  type error_counter is protected body
    variable errors : natural := 0;

    procedure add(message : string) is
    begin
      errors := errors + 1;
      report message severity error;
      assert errors < 5 report "stopped after 5 errors" severity failure;
    end procedure;

    impure function count return natural is
    begin
      return errors;
    end function;
  end protected body;
  -- end:counter_body

  -- listing:random_body
  type random_source is protected body
    variable seed1, seed2 : positive := 1;

    impure function number(low, high : integer) return integer is
      variable x : real;
    begin
      uniform(seed1, seed2, x);
      return low + integer(floor(x * real(high - low + 1)));
    end function;

    procedure start(seed : positive) is
      variable unused : integer;
    begin
      seed1 := seed;
      seed2 := 1;
      for i in 1 to 4 loop
        unused := number(0, 1);
      end loop;
    end procedure;

    impure function word return byte is
    begin
      return std_logic_vector(to_unsigned(number(0, 255), 8));
    end function;
  end protected body;
  -- end:random_body

  -- listing:queue_body
  type word_queue is protected body
    type place;
    type pointer is access place;
    type place is record
      word   : byte;
      behind : pointer;
    end record;

    variable first, last : pointer := null;
    variable words : natural := 0;

    procedure push(word : byte) is
      variable new_place : pointer := new place'(word, null);
    begin
      if words = 0 then
        first := new_place;
      else
        last.behind := new_place;
      end if;
      last := new_place;
      words := words + 1;
    end procedure;

    procedure pop(word : out byte) is
      variable old_place : pointer := first;
    begin
      assert words > 0 report "pop from an empty queue" severity failure;
      word := old_place.word;
      first := old_place.behind;
      deallocate(old_place);
      words := words - 1;
    end procedure;

    impure function length return natural is
    begin
      return words;
    end function;
  end protected body;
  -- end:queue_body
end package body;
