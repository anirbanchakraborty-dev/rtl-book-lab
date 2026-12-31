-- Four senders and one director for the stream arbiter, in plain VHDL.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity together is
end entity;

architecture sim of together is
  constant INPUTS : positive := 4;

  signal clk       : std_logic                             := '0';
  signal rst       : std_logic                             := '1';
  signal running   : boolean                               := true;
  signal in_valid  : std_logic_vector(INPUTS - 1 downto 0) := (others => '0');
  signal in_ready  : std_logic_vector(INPUTS - 1 downto 0);
  signal in_data   : std_logic_vector(8 * INPUTS - 1 downto 0);
  signal out_valid : std_logic;
  signal out_data  : std_logic_vector(7 downto 0);
  signal source    : std_logic_vector(1 downto 0);

  signal all_asked : natural := 0;  -- cycles in which all inputs asked
  signal longest   : natural := 0;  -- words of the others that went ahead of a waiting one
  signal came      : natural := 0;

  -- listing:orders
  type order_t is record
    number : natural;  -- goes up with every new order
    words  : natural;
    gap    : natural;  -- idle cycles before each word
  end record;

  type order_array is array (natural range <>) of order_t;
  type number_array is array (natural range <>) of natural;

  signal orders   : order_array(0 to INPUTS - 1) := (others => (0, 0, 0));
  signal finished : number_array(0 to INPUTS - 1) := (others => 0);
  -- end:orders
begin

  clk <= not clk after 5 ns when running else '0';

  dut : entity work.stream_arbiter
    port map (
      clk        => clk,
      rst        => rst,
      in_valid   => in_valid,
      in_ready   => in_ready,
      in_data    => in_data,
      out_valid  => out_valid,
      out_ready  => '1',
      out_data   => out_data,
      out_source => source
    );

  -- listing:senders
  senders : for i in 0 to INPUTS - 1 generate
    process is
      variable value : unsigned(7 downto 0) := (others => '0');
    begin
      wait until orders(i).number /= finished(i);
      for word in 1 to orders(i).words loop
        for idle in 1 to orders(i).gap loop
          wait until rising_edge(clk);
        end loop;
        in_valid(i)                     <= '1';
        in_data(8 * i + 7 downto 8 * i) <= std_logic_vector(value);
        wait until rising_edge(clk) and in_ready(i) = '1';
        in_valid(i) <= '0';
        value       := value + 1;
      end loop;
      finished(i) <= orders(i).number;
    end process;
  end generate;
  -- end:senders

  -- listing:director
  director : process is
    procedure send (number, words, gap : natural) is
    begin
      orders(number) <= (orders(number).number + 1, words, gap);
    end procedure;

    procedure wait_for_all is
    begin
      wait for 0 ns;  -- the new orders become visible
      for i in 0 to INPUTS - 1 loop
        if finished(i) /= orders(i).number then
          wait until finished(i) = orders(i).number;
        end if;
      end loop;
    end procedure;
  begin
    wait until rising_edge(clk) and rst = '0';

    for turn in 1 to 60 loop
      for i in 0 to INPUTS - 1 loop
        send(i, words => 1, gap => 0);
      end loop;
      wait_for_all;
    end loop;
    report "meeting: all asked in " & to_string(all_asked) & " cycles, at most " &
      to_string(longest) & " words went first";

    for quiet in 0 to INPUTS - 1 loop
      for i in 0 to INPUTS - 1 loop
        if i = quiet then
          send(i, words => 5, gap => 6);
        else
          send(i, words => 40, gap => 0);
        end if;
      end loop;
      wait_for_all;
    end loop;
    report "crowd: at most " & to_string(longest) & " words went first";

    wait until rising_edge(clk) and out_valid = '0';
    assert came = 4 * 60 + 4 * 125
      report "only " & to_string(came) & " words came out" severity failure;
    report "pass";
    running <= false;
    wait;
  end process;
  -- end:director

  watch : process (clk) is
    type counts is array (0 to INPUTS - 1) of natural;
    variable waited   : counts                               := (others => 0);
    variable expected : counts                               := (others => 0);
    variable from     : natural range 0 to INPUTS - 1;
  begin
    if rising_edge(clk) and rst = '0' then
      if and in_valid = '1' then
        all_asked <= all_asked + 1;
      end if;

      for i in waited'range loop
        if in_valid(i) = '0' or in_ready(i) = '1' then
          waited(i) := 0;
        elsif or (in_valid and in_ready) = '1' then
          waited(i) := waited(i) + 1;
          assert waited(i) < INPUTS
            report "input " & to_string(i) & " still waits after " & to_string(waited(i)) &
              " words of the others" severity failure;
          longest <= maximum(longest, waited(i));
        end if;
      end loop;

      if out_valid = '1' then
        from := to_integer(unsigned(source));
        assert unsigned(out_data) = expected(from) mod 256
          report "a wrong word came from input " & to_string(from) severity failure;
        expected(from) := expected(from) + 1;
        came           <= came + 1;
      end if;
    end if;
  end process;

  rst <= '0' after 12 ns;

end architecture;
