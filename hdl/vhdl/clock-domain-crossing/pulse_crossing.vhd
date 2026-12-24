library ieee;
use ieee.std_logic_1164.all;

entity pulse_crossing is
  generic (
    STAGES : integer range 2 to integer'high := 2
  );
  port (
    in_clk    : in  std_logic;
    in_rst    : in  std_logic;
    in_pulse  : in  std_logic;
    out_clk   : in  std_logic;
    out_rst   : in  std_logic;
    out_pulse : out std_logic
  );
end entity;

architecture rtl of pulse_crossing is
  -- listing:body
  signal level, seen, previous : std_logic;
begin

  -- The domain of in_clk
  process (in_clk)
  begin
    if rising_edge(in_clk) then
      if in_rst then
        level <= '0';
      elsif in_pulse then
        level <= not level;
      end if;
    end if;
  end process;

  -- The domain of out_clk
  level_to_out : entity work.synchronizer
    generic map (STAGES => STAGES)
    port map (
      clk => out_clk,
      rst => out_rst,
      d   => level,
      q   => seen
    );

  process (out_clk)
  begin
    if rising_edge(out_clk) then
      if out_rst then
        previous <= '0';
      else
        previous <= seen;
      end if;
    end if;
  end process;

  out_pulse <= seen xor previous;
  -- end:body

end architecture;
