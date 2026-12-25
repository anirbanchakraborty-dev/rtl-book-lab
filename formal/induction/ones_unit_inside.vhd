-- The rules of serial_ones in a verification unit, which sees the registers of the architecture.
vunit ones_unit_inside (serial_ones(rtl)) {
  default clock is rising_edge(clk);

  signal started : std_logic := '0';
  signal waiting : std_logic;
  signal offered : std_logic_vector(3 downto 0);
  signal since   : unsigned(3 downto 0);
  signal word    : std_logic_vector(7 downto 0);
  signal done    : std_logic_vector(7 downto 0);

  function ones_of(value : std_logic_vector) return unsigned is
    variable total : unsigned(3 downto 0) := (others => '0');
  begin
    for i in value'range loop
      if value(i) then
        total := total + 1;
      end if;
    end loop;
    return total;
  end function;

  process (clk)
  begin
    if rising_edge(clk) then
      started <= '1';
      waiting <= out_valid and not out_ready;
      offered <= out_data;
      if in_valid and in_ready then
        since <= to_unsigned(1, 4);
        word  <= in_data;
      elsif since = 9 then
        since <= (others => '0');
      elsif since /= 0 then
        since <= since + 1;
      end if;
      if rst then
        waiting <= '0';
        since   <= (others => '0');
      end if;
    end if;
  end process;

  reset_first : assume always (not started -> rst);

  -- listing:rules
  offer_stands : assert always ((not rst and waiting) -> out_valid);
  result_stands : assert always ((not rst and waiting) -> out_data = offered);
  takes_eight : assert always ((rst = '0' and since /= 0) -> (out_valid = '1') = (since = 9));
  closed_while_busy : assert always ((rst = '0' and since /= 0) -> not in_ready);
  counts_ones : assert always ((rst = '0' and since = 9) -> unsigned(out_data) = ones_of(word));
  -- end:rules

  -- listing:helpers
  done <= std_logic_vector(shift_left(to_unsigned(1, 8), to_integer(place)) - 1);

  same_place : assert always ((not rst and busy) -> since = resize(place, 4) + 1);
  same_rest : assert always ((not rst and busy) -> rest = std_logic_vector(shift_right(unsigned(word), to_integer(place))));
  count_so_far : assert always ((not rst and busy) -> ones = ones_of(word and done));
  -- end:helpers
}
