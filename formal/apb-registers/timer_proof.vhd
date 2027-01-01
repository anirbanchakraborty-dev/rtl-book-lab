-- The APB timer behind its contract.
library ieee;
use ieee.std_logic_1164.all;

entity timer_proof is
  port (
    clk     : in std_logic;
    rst     : in std_logic;
    psel    : in std_logic;
    penable : in std_logic;
    pwrite  : in std_logic;
    paddr   : in std_logic_vector(7 downto 0);
    pwdata  : in std_logic_vector(31 downto 0);
    pstrb   : in std_logic_vector(3 downto 0)
  );
end entity;

architecture rules of timer_proof is
  signal pready, pslverr, irq : std_logic;
  signal prdata               : std_logic_vector(31 downto 0);
  signal started              : std_logic := '0';

  default clock is rising_edge(clk);
begin

  started <= '1' when rising_edge(clk);
  assume always started = '1' or rst = '1';

  dut : entity work.apb_timer
    port map (
      clk     => clk,
      rst     => rst,
      psel    => psel,
      penable => penable,
      pwrite  => pwrite,
      paddr   => paddr,
      pwdata  => pwdata,
      pstrb   => pstrb,
      pready  => pready,
      prdata  => prdata,
      pslverr => pslverr,
      irq     => irq
    );

  contract : entity work.apb_contract
    port map (
      clk     => clk,
      rst     => rst,
      psel    => psel,
      penable => penable,
      pwrite  => pwrite,
      paddr   => paddr,
      pwdata  => pwdata,
      pstrb   => pstrb,
      pready  => pready,
      pslverr => pslverr
    );

end architecture;
