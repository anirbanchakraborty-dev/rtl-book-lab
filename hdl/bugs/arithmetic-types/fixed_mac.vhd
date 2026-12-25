library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Adds up products of two numbers with 7 fraction bits each.
entity fixed_mac is
  port (
    clk   : in  std_logic;
    reset : in  std_logic;
    valid : in  std_logic;
    first : in  std_logic;
    x     : in  std_logic_vector(7 downto 0);
    c     : in  std_logic_vector(7 downto 0);
    total : out std_logic_vector(19 downto 0);
    y     : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of fixed_mac is
  -- listing:body
  signal product : signed(15 downto 0);
  signal sum     : signed(19 downto 0);
begin
  product <= signed(x) * signed(c);

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        sum <= (others => '0');
      elsif valid = '1' then
        if first = '1' then
          sum <= signed(resize(unsigned(product), 20));
        else
          sum <= sum + signed(resize(unsigned(product), 20));
        end if;
      end if;
    end if;
  end process;

  total <= std_logic_vector(sum);

  to_output : entity work.round_saturate
    port map (
      value => std_logic_vector(sum),
      y     => y
    );
  -- end:body
end architecture;
