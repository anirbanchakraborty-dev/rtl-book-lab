-- One APB port: turns the transfers on the bus into writes of one cycle and captured reads.
library ieee;
use ieee.std_logic_1164.all;

entity apb_port is
  port (
    clk     : in  std_logic;
    rst     : in  std_logic;
    psel    : in  std_logic;
    penable : in  std_logic;
    pwrite  : in  std_logic;
    pready  : out std_logic;
    prdata  : out std_logic_vector(31 downto 0);
    pslverr : out std_logic;
    write   : out std_logic;
    read    : out std_logic;
    rdata   : in  std_logic_vector(31 downto 0);
    refused : in  std_logic
  );
end entity;

architecture rtl of apb_port is
  -- listing:answer
  signal enabled, captured : std_logic;
begin

  enabled <= psel and penable;
  pready  <= pwrite or captured;
  pslverr <= enabled and pready and refused;
  write   <= enabled and pwrite and not refused;
  read    <= enabled and not pwrite and not captured and not refused;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        captured <= '0';
        prdata   <= (others => '0');
      else
        captured <= enabled and not pwrite and not captured;
        if enabled = '1' and pwrite = '0' and captured = '0' then
          prdata <= (others => '0');
          if refused = '0' then
            prdata <= rdata;
          end if;
        end if;
      end if;
    end if;
  end process;
  -- end:answer

end architecture;
