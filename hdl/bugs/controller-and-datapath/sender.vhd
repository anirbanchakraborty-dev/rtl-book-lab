library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sender is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    start : in  std_logic;
    data  : in  std_logic_vector(7 downto 0);
    sout  : out std_logic;
    busy  : out std_logic
  );
end entity;

architecture rtl of sender is
  signal load, last : std_logic;
  signal count : unsigned(2 downto 0);
begin

  control : entity work.send_fsm
    port map (
      clk   => clk,
      rst   => rst,
      start => start,
      last  => last,
      load  => load,
      busy  => busy
    );

  datapath : entity work.send8
    port map (
      clk  => clk,
      load => load,
      data => data,
      sout => sout
    );

  process (clk)
  begin
    if rising_edge(clk) then
      if load = '1' then
        count <= "000";
      else
        count <= count + 1;
      end if;
    end if;
  end process;

  last <= '1' when count = 6 else '0';

end architecture;
