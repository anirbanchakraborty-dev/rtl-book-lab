library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.icmp.all;

-- Answers echo requests and remembers the gateway of a redirect message.
entity icmp_host is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_byte   : in  std_logic_vector(7 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_byte  : out std_logic_vector(7 downto 0);
    last_ping : out std_logic_vector(15 downto 0);
    gateway   : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of icmp_host is
  signal request, reply               : header_t;
  signal request_valid, request_ready : std_logic;
  signal reply_valid, reply_ready     : std_logic;
  signal is_ping                      : std_logic;
begin

  unpack : entity work.header_unpacker
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => in_valid,
      in_ready  => in_ready,
      in_byte   => in_byte,
      out_valid => request_valid,
      out_ready => request_ready,
      header    => request
    );

  -- listing:decide
  is_ping       <= '1' when request.kind = ECHO_REQUEST and request.code = x"00" else '0';
  reply_valid   <= request_valid and is_ping;
  request_ready <= reply_ready or not is_ping;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        last_ping <= (others => '0');
        gateway   <= (others => '0');
      elsif request_valid and request_ready then
        if is_ping then
          last_ping <= to_echo(request.rest).sequence_number;
        end if;
        if request.kind = REDIRECT then
          gateway <= request.rest;
        end if;
      end if;
    end if;
  end process;
  -- end:decide

  -- listing:reply
  reply <= reply_to(request);

  pack : entity work.header_packer
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => reply_valid,
      in_ready  => reply_ready,
      header    => reply,
      out_valid => out_valid,
      out_ready => out_ready,
      out_byte  => out_byte
    );
  -- end:reply

end architecture;
