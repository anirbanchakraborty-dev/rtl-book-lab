-- The rules of a FIFO in a verification unit, which also sees its pointers and its memory.
vunit fifo_unit_inside (fifo(rtl)) {
  default clock is rising_edge(clk);

  signal started   : std_logic := '0';
  signal choose    : std_logic;
  signal following : std_logic;
  signal word      : std_logic_vector(WIDTH - 1 downto 0);
  signal ahead     : unsigned(ADDR_BITS + 1 downto 0);
  signal slot      : unsigned(ADDR_BITS downto 0);

  process (clk)
  begin
    if rising_edge(clk) then
      started <= '1';
    end if;
  end process;

  starts_in_reset : assume always started = '1' or rst = '1';

  -- listing:helpers
  rules : entity work.fifo_rules
    generic map (ADDR_BITS => ADDR_BITS, WIDTH => WIDTH)
    port map (
      clk => clk, rst => rst,
      in_valid => in_valid, in_ready => in_ready, in_data => in_data,
      out_valid => out_valid, out_ready => out_ready, out_data => out_data,
      count => count, choose => choose,
      now_following => following, now_word => word, now_ahead => ahead
    );

  slot <= rd_ptr + ahead(ADDR_BITS downto 0);

  same_word : assert always rst = '1' or following = '0'
    or mem(to_integer(slot(ADDR_BITS - 1 downto 0))) = word;
  -- end:helpers

  comes_out : cover {rst = '0' and following = '1' and ahead = 0 and out_valid = '1' and out_ready = '1'};
}
