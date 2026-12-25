-- The joint of the two streams between its three contracts.
library ieee;
use ieee.std_logic_1164.all;

entity merge_proof is
  port (
    clk       : in std_logic;
    rst       : in std_logic;
    in_valid  : in std_logic_vector(1 downto 0);
    in_data   : in std_logic_vector(15 downto 0);
    out_ready : in std_logic
  );
end entity;

architecture rules of merge_proof is
  signal in_ready  : std_logic_vector(1 downto 0);
  signal out_valid : std_logic;
  signal out_data  : std_logic_vector(7 downto 0);
  signal started   : std_logic := '0';

  default clock is rising_edge(clk);
begin

  dut : entity work.merge_two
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
  first : entity work.stream_contract
    generic map (
      SOURCE   => false,
      PATIENCE => 23
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => in_valid(0),
      ready => in_ready(0),
      data  => in_data(7 downto 0)
    );

  second : entity work.stream_contract
    generic map (
      SOURCE => false
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => in_valid(1),
      ready => in_ready(1),
      data  => in_data(15 downto 8)
    );

  words : entity work.stream_contract
    generic map (
      SOURCE   => true,
      PATIENCE => 12
    )
    port map (
      clk   => clk,
      rst   => rst,
      valid => out_valid,
      ready => out_ready,
      data  => out_data
    );
  -- end:contracts

  started <= '1' when rising_edge(clk);
  assume always (started or rst);

end architecture;
