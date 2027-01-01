-- The register map of the timer: which address holds which bits, and what a write does to them.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity timer_registers is
  port (
    clk     : in  std_logic;
    rst     : in  std_logic;
    write   : in  std_logic;
    address : in  std_logic_vector(7 downto 0);
    pwrite  : in  std_logic;
    wdata   : in  std_logic_vector(31 downto 0);
    strobe  : in  std_logic_vector(3 downto 0);
    rdata   : out std_logic_vector(31 downto 0);
    refused : out std_logic;
    enable  : out std_logic;
    period  : out unsigned(15 downto 0);
    count   : in  unsigned(15 downto 0);
    expire  : in  std_logic;
    irq     : out std_logic
  );
end entity;

architecture rtl of timer_registers is
  constant CONTROL : std_logic_vector(7 downto 0) := x"00";
  constant LENGTH  : std_logic_vector(7 downto 0) := x"04";
  constant PRESENT : std_logic_vector(7 downto 0) := x"08";
  constant STATUS  : std_logic_vector(7 downto 0) := x"0c";
  constant IDENT   : std_logic_vector(7 downto 0) := x"10";

  signal irq_enable, expired : std_logic;
begin

  -- listing:map
  process (all)
  begin
    rdata   <= (others => '0');
    refused <= '0';
    case address is
      when CONTROL => rdata(1 downto 0)  <= irq_enable & enable;
      when LENGTH  => rdata(15 downto 0) <= std_logic_vector(period);
      when PRESENT =>
        rdata(15 downto 0) <= std_logic_vector(count);
        refused            <= pwrite;
      when STATUS => rdata(0) <= expired;
      when IDENT =>
        rdata   <= x"54494d31";
        refused <= pwrite;
      when others => refused <= '1';
    end case;
  end process;
  -- end:map

  -- listing:writes
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        enable     <= '0';
        irq_enable <= '0';
        period     <= (others => '1');
        expired    <= '0';
      else
        if write = '1' and address = CONTROL and strobe(0) = '1' then
          enable     <= wdata(0);
          irq_enable <= wdata(1);
        end if;
        if write = '1' and address = LENGTH and strobe(0) = '1' then
          period(7 downto 0) <= unsigned(wdata(7 downto 0));
        end if;
        if write = '1' and address = LENGTH and strobe(1) = '1' then
          period(15 downto 8) <= unsigned(wdata(15 downto 8));
        end if;

        if write = '1' and address = STATUS and strobe(0) = '1' and wdata(0) = '1' then
          expired <= '0';
        end if;
        if expire = '1' then
          expired <= '1';
        end if;
      end if;
    end if;
  end process;

  irq <= irq_enable and expired;
  -- end:writes

end architecture;
