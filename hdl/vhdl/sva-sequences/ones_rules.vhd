library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The rules of ones_rules.sv. The clocks behind each rule are kept in registers.
entity ones_rules is
  port (
    clk       : in std_logic;
    rst       : in std_logic;
    in_valid  : in std_logic;
    in_ready  : in std_logic;
    in_data   : in std_logic_vector(7 downto 0);
    out_valid : in std_logic;
    out_ready : in std_logic;
    out_data  : in std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of ones_rules is
  -- listing:signals
  signal waiting : std_logic;
  signal offered : std_logic_vector(3 downto 0);
  signal since   : integer range 0 to 9;
  signal word    : std_logic_vector(7 downto 0);
  -- end:signals

  function ones_of(value : std_logic_vector) return natural is
    variable total : natural := 0;
  begin
    for i in value'range loop
      if value(i) = '1' then
        total := total + 1;
      end if;
    end loop;
    return total;
  end function;
begin

  -- listing:memory
  remember : process (clk)
  begin
    if rising_edge(clk) then
      waiting <= out_valid and not out_ready;
      offered <= out_data;
      if in_valid and in_ready then
        since <= 1;
        word  <= in_data;
      elsif since = 9 then
        since <= 0;
      elsif since /= 0 then
        since <= since + 1;
      end if;
      if rst then
        waiting <= '0';
        since   <= 0;
      end if;
    end if;
  end process;
  -- end:memory

  -- listing:check
  check : process (clk)
  begin
    if rising_edge(clk) and rst = '0' then
      if waiting then
        assert out_valid
          report "the offer was withdrawn"
          severity error;
        assert out_data = offered
          report "the result changed while it waited"
          severity error;
      end if;
      if since /= 0 then
        assert (since = 9) = (out_valid = '1')
          report "the result did not come after eight clocks"
          severity error;
        assert not in_ready
          report "ready came back too soon"
          severity error;
      end if;
      if since = 9 then
        assert unsigned(out_data) = ones_of(word)
          report "the result is not the number of ones"
          severity error;
      end if;
    end if;
  end process;
  -- end:check

end architecture;
