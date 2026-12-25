library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Counts the ones of a word. It reads the word first and says that it has taken it one clock later.
entity late_ones is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(7 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of late_ones is
  signal busy  : std_logic;
  signal place : unsigned(2 downto 0);
  signal rest  : std_logic_vector(7 downto 0);
  signal ones  : unsigned(3 downto 0);
begin

  out_data <= std_logic_vector(ones);

  process (clk)
  begin
    if rising_edge(clk) then
      in_ready <= '0';
      if rst then
        busy      <= '0';
        out_valid <= '0';
      elsif busy then
        ones  <= ones + ("" & rest(0));
        rest  <= '0' & rest(7 downto 1);
        place <= place + 1;
        if place = 7 then
          busy      <= '0';
          out_valid <= '1';
        end if;
      elsif out_valid then
        if out_ready then
          out_valid <= '0';
        end if;
        -- listing:fault
        -- The planted fault: it waits for its own in_ready, which only this branch sets.
      elsif in_valid and in_ready then
        -- end:fault
        in_ready <= '1';
        busy     <= '1';
        rest     <= in_data;
        place    <= (others => '0');
        ones     <= (others => '0');
      end if;
    end if;
  end process;

end architecture;
