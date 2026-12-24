library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.icmp.all;

-- Collects eight bytes and gives them as one header.
entity header_unpacker is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_byte   : in  std_logic_vector(7 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    header    : out header_t
  );
end entity;

architecture rtl of header_unpacker is
  signal bytes : std_logic_vector(63 downto 0);
  signal count : unsigned(3 downto 0);
begin

  -- listing:body
  in_ready  <= not count(3);
  out_valid <= count(3);
  header    <= to_header(bytes);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        count <= (others => '0');
      elsif in_valid and in_ready then
        count <= count + 1;
      elsif out_valid and out_ready then
        count <= (others => '0');
      end if;
      if in_valid and in_ready then
        bytes <= bytes(55 downto 0) & in_byte;
      end if;
    end if;
  end process;
  -- end:body

end architecture;
