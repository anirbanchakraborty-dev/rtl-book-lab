library ieee;
use ieee.std_logic_1164.all;

-- One register for a payload of any type, with a valid-ready handshake on both sides.
entity register_slice is
  generic (
    type payload_t
  );
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  payload_t;
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out payload_t
  );
end entity;

architecture rtl of register_slice is
begin

  -- listing:body
  in_ready <= not out_valid or out_ready;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        out_valid <= '0';
      elsif in_ready then
        out_valid <= in_valid;
      end if;
      if in_ready then
        out_data <= in_data;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
