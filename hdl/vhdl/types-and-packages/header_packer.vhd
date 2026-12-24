library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.icmp.all;

-- Takes one header and sends its eight bytes, the leftmost first.
entity header_packer is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    header    : in  header_t;
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_byte  : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of header_packer is
  signal bytes : std_logic_vector(63 downto 0);
  signal left  : unsigned(3 downto 0);
begin

  -- listing:body
  in_ready  <= '1' when left = 0 else '0';
  out_valid <= '1' when left /= 0 else '0';
  out_byte  <= bytes(63 downto 56);

  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        left <= (others => '0');
      elsif in_valid and in_ready then
        left <= to_unsigned(8, 4);
      elsif out_valid and out_ready then
        left <= left - 1;
      end if;
      if in_valid and in_ready then
        bytes <= to_bits(header);
      elsif out_valid and out_ready then
        bytes <= bytes(55 downto 0) & x"00";
      end if;
    end if;
  end process;
  -- end:body

end architecture;
