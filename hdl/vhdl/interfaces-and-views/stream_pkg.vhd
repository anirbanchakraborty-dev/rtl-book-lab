library ieee;
use ieee.std_logic_1164.all;

-- One link of a stream: a word, and the two signals of its handshake.
package stream_pkg is
  -- listing:bundle
  type stream is record
    valid : std_logic;
    ready : std_logic;
    data  : std_logic_vector;
  end record;

  view source of stream is
    valid : out;
    ready : in;
    data  : out;
  end view;

  alias sink is source'converse;
  -- end:bundle

  type stream_array is array (natural range <>) of stream;
end package;
