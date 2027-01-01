-- Feeds one CRC unit with random messages and compares it with its own model after every clock edge.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use work.crc_model.all;

entity crc_tester is
  generic (
    SEED   : positive;
    CYCLES : positive := 2000
  );
  port (
    clk  : in  std_logic;
    rst  : in  std_logic;
    done : out boolean := false
  );
end entity;

architecture sim of crc_tester is
  signal start, in_valid : std_logic            := '0';
  signal in_byte         : unsigned(7 downto 0) := (others => '0');
  signal crc             : unsigned(31 downto 0);
begin

  dut : entity work.crc32
    port map (clk => clk, rst => rst, start => start, in_valid => in_valid, in_byte => in_byte, crc => crc);

  -- listing:compare
  process
    variable model, unused, data : integer;
    variable first               : positive := SEED;
    variable second              : positive := 1;
    variable expected            : unsigned(31 downto 0);

    impure function pick (below : positive) return natural is
      variable x : real;
    begin
      uniform(first, second, x);
      return natural(trunc(x * real(below)));
    end function;
  begin
    model := crc_new;
    wait until rst = '0';
    for cycle in 1 to CYCLES loop
      wait until falling_edge(clk);
      data     := pick(256);
      start    <= '1' when pick(10) = 0 else '0';
      in_valid <= '1' when pick(4) /= 0 else '0';
      in_byte  <= to_unsigned(data, 8);
      wait until rising_edge(clk);
      if start = '1' then
        unused := crc_start(model);
      end if;
      if in_valid = '1' then
        unused := crc_byte(model, data);
      end if;
      wait for 1 ns;
      expected := unsigned(to_signed(crc_value(model), 32));
      assert crc = expected
        report "crc is " & to_hstring(crc) & ", the model has " & to_hstring(expected)
        severity failure;
    end loop;
    done <= true;
    wait;
  end process;
  -- end:compare

end architecture;
