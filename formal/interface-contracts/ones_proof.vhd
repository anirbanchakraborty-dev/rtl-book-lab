-- The counter between its two contracts, with the rules about the count itself.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ones_proof is
  port (
    clk       : in std_logic;
    rst       : in std_logic;
    in_valid  : in std_logic;
    in_data   : in std_logic_vector(7 downto 0);
    out_ready : in std_logic
  );
end entity;

architecture rules of ones_proof is
  signal in_ready  : std_logic;
  signal out_valid : std_logic;
  signal out_data  : std_logic_vector(3 downto 0);
  signal started   : std_logic := '0';
  signal taken     : std_logic := '0';
  signal word      : std_logic_vector(7 downto 0);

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

  default clock is rising_edge(clk);
begin

  dut : entity work.ones_in_place
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => in_valid,
      in_ready  => in_ready,
      in_data   => in_data,
      out_valid => out_valid,
      out_ready => out_ready,
      out_data  => out_data
    );

  -- listing:contracts
  words : entity work.stream_contract
    generic map (
      SOURCE   => false,
      PATIENCE => 12
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => in_valid,
      ready => in_ready,
      data  => in_data
    );

  counts : entity work.stream_contract
    generic map (
      WIDTH    => 4,
      SOURCE   => true,
      PATIENCE => 4
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => out_valid,
      ready => out_ready,
      data  => out_data
    );
  -- end:contracts

  -- listing:rules
  process (clk)
  begin
    if rising_edge(clk) then
      started <= '1';
      taken   <= not rst and in_valid and in_ready;
      word    <= in_data;
    end if;
  end process;

  assume always (started or rst);

  count_follows : assert always ((taken and not rst) -> out_valid);
  counts_ones   : assert always ((taken and not rst) -> unsigned(out_data) = ones_of(word));
  -- end:rules

end architecture;
