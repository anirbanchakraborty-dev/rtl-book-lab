library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Counts the ones of a word, one bit in each clock.
entity serial_ones is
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

architecture rtl of serial_ones is
  signal busy   : std_logic;
  signal place  : unsigned(2 downto 0);
  signal rest   : std_logic_vector(7 downto 0);
  signal ones   : unsigned(3 downto 0);
  signal waited : unsigned(5 downto 0);
begin

  in_ready <= not busy and not out_valid;
  out_data <= std_logic_vector(ones);

  -- listing:body
  process (clk)
  begin
    if rising_edge(clk) then
      if rst then
        busy      <= '0';
        out_valid <= '0';
        place     <= (others => '0');
        rest      <= (others => '0');
        ones      <= (others => '0');
        waited    <= (others => '0');
      elsif in_valid and in_ready then
        busy  <= '1';
        place <= (others => '0');
        rest  <= in_data;
        ones  <= (others => '0');
      elsif busy then
        place <= place + 1;
        rest  <= '0' & rest(7 downto 1);
        ones  <= ones + ("" & rest(0));
        if place = 7 then
          busy      <= '0';
          out_valid <= '1';
        end if;
      -- listing:fault
      -- The planted fault: a result that has waited for sixty-four clocks is thrown away.
      elsif out_valid then
        waited <= waited + 1;
        if out_ready = '1' or waited = 63 then
          out_valid <= '0';
          waited    <= (others => '0');
        end if;
      -- end:fault
      end if;
    end if;
  end process;
  -- end:body

end architecture;
