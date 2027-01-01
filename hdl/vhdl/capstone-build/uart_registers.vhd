-- The register map of the UART: what each address holds, and what a write or a read does.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart_registers is
  port (
    clk            : in  std_logic;
    rst            : in  std_logic;
    write          : in  std_logic;
    read           : in  std_logic;
    address        : in  std_logic_vector(7 downto 0);
    pwrite         : in  std_logic;
    wdata          : in  std_logic_vector(31 downto 0);
    strobe         : in  std_logic_vector(3 downto 0);
    rdata          : out std_logic_vector(31 downto 0);
    refused        : out std_logic;
    divisor        : out unsigned(15 downto 0);
    send_valid     : out std_logic;
    send_ready     : in  std_logic;
    send_data      : out std_logic_vector(7 downto 0);
    to_send        : in  unsigned(4 downto 0);
    busy           : in  std_logic;
    received_valid : in  std_logic;
    received_ready : out std_logic;
    received_data  : in  std_logic_vector(8 downto 0);
    received       : in  unsigned(4 downto 0);
    overrun        : in  std_logic;
    irq            : out std_logic
  );
end entity;

architecture rtl of uart_registers is
  constant CONTROL : std_logic_vector(7 downto 0) := x"00";
  constant SPEED   : std_logic_vector(7 downto 0) := x"04";
  constant STATUS  : std_logic_vector(7 downto 0) := x"08";
  constant DATA    : std_logic_vector(7 downto 0) := x"0c";
  constant IDENT   : std_logic_vector(7 downto 0) := x"10";

  signal irq_enable, events : std_logic_vector(2 downto 0);
  signal lost               : std_logic;
begin

  -- listing:map
  events(0) <= received_valid;
  events(1) <= '1' when to_send = 0 else '0';
  events(2) <= lost;

  process (all)
  begin
    rdata   <= (others => '0');
    refused <= '0';
    case address is
      when CONTROL => rdata(2 downto 0)  <= irq_enable;
      when SPEED   => rdata(15 downto 0) <= std_logic_vector(divisor);
      when STATUS =>
        rdata(2 downto 0)   <= events;
        rdata(3)            <= busy;
        rdata(12 downto 8)  <= std_logic_vector(received);
        rdata(20 downto 16) <= std_logic_vector(to_send);
      when DATA =>
        if received_valid = '1' then
          rdata(9 downto 0) <= '1' & received_data;
        end if;
        refused <= pwrite and not send_ready;
      when IDENT =>
        rdata   <= x"55415254";
        refused <= pwrite;
      when others => refused <= '1';
    end case;
  end process;
  -- end:map

  -- listing:data
  send_valid     <= '1' when write = '1' and address = DATA and strobe(0) = '1' else '0';
  send_data      <= wdata(7 downto 0);
  received_ready <= '1' when read = '1' and address = DATA else '0';
  -- end:data

  -- listing:writes
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        irq_enable <= (others => '0');
        divisor    <= to_unsigned(27, 16);
        lost       <= '0';
      else
        if write = '1' and address = CONTROL and strobe(0) = '1' then
          irq_enable <= wdata(2 downto 0);
        end if;
        if write = '1' and address = SPEED and strobe(0) = '1' then
          divisor(7 downto 0) <= unsigned(wdata(7 downto 0));
        end if;
        if write = '1' and address = SPEED and strobe(1) = '1' then
          divisor(15 downto 8) <= unsigned(wdata(15 downto 8));
        end if;

        if write = '1' and address = STATUS and strobe(0) = '1' and wdata(2) = '1' then
          lost <= '0';
        end if;
        if overrun = '1' then
          lost <= '1';
        end if;
      end if;
    end if;
  end process;

  irq <= '1' when (irq_enable and events) /= "000" else '0';
  -- end:writes

end architecture;
