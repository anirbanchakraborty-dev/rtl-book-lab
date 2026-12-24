library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package icmp is

  -- listing:kind
  type kind_t is (ECHO_REPLY, REDIRECT, ECHO_REQUEST, OTHER);
  -- end:kind

  -- listing:header
  type echo_t is record
    identifier      : std_logic_vector(15 downto 0);
    sequence_number : std_logic_vector(15 downto 0);
  end record;

  type header_t is record
    kind     : kind_t;
    code     : std_logic_vector(7 downto 0);
    checksum : std_logic_vector(15 downto 0);
    rest     : std_logic_vector(31 downto 0);
  end record;
  -- end:header

  -- listing:declarations
  function to_header(bits : std_logic_vector(63 downto 0)) return header_t;
  function to_bits(header : header_t) return std_logic_vector;
  function to_echo(rest : std_logic_vector(31 downto 0)) return echo_t;

  -- Add two numbers, and add the carry back in at the right.
  function add_ones(a, b : std_logic_vector(15 downto 0)) return std_logic_vector;

  -- The answer to an echo request.
  function reply_to(request : header_t) return header_t;
  -- end:declarations

end package;

package body icmp is

  -- listing:codes
  function to_kind(bits : std_logic_vector(7 downto 0)) return kind_t is
  begin
    case bits is
      when x"00"  => return ECHO_REPLY;
      when x"05"  => return REDIRECT;
      when x"08"  => return ECHO_REQUEST;
      when others => return OTHER;
    end case;
  end function;

  function to_bits(kind : kind_t) return std_logic_vector is
  begin
    case kind is
      when ECHO_REPLY   => return x"00";
      when REDIRECT     => return x"05";
      when ECHO_REQUEST => return x"08";
      when OTHER        => return x"FF";
    end case;
  end function;
  -- end:codes

  -- listing:conversions
  function to_header(bits : std_logic_vector(63 downto 0)) return header_t is
  begin
    return (
      kind     => to_kind(bits(63 downto 56)),
      code     => bits(55 downto 48),
      checksum => bits(47 downto 32),
      rest     => bits(31 downto 0)
    );
  end function;

  function to_bits(header : header_t) return std_logic_vector is
  begin
    return to_bits(header.kind) & header.code & header.checksum & header.rest;
  end function;

  function to_echo(rest : std_logic_vector(31 downto 0)) return echo_t is
  begin
    return (identifier => rest(31 downto 16), sequence_number => rest(15 downto 0));
  end function;
  -- end:conversions

  -- listing:functions
  function add_ones(a, b : std_logic_vector(15 downto 0)) return std_logic_vector is
    variable sum : unsigned(16 downto 0);
  begin
    sum := ('0' & unsigned(a)) + ('0' & unsigned(b));
    return std_logic_vector(sum(15 downto 0) + ("" & sum(16)));
  end function;

  function reply_to(request : header_t) return header_t is
    variable reply : header_t;
  begin
    reply          := request;
    reply.kind     := ECHO_REPLY;
    reply.checksum := add_ones(request.checksum, to_bits(ECHO_REQUEST) & x"00");
    return reply;
  end function;
  -- end:functions

end package body;
