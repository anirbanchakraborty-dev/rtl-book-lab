-- A calculator that answers a sum at once and a product nine clocks later. Each question has a
-- label, and the answer brings it back, because a later sum may overtake an earlier product.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity calculator is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_label  : in  std_logic_vector(3 downto 0);
    in_times  : in  std_logic;
    in_a      : in  std_logic_vector(7 downto 0);
    in_b      : in  std_logic_vector(7 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_label : out std_logic_vector(3 downto 0);
    out_value : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of calculator is
  -- listing:body
  signal mul_asked, mul_ready, mul_done, mul_taken : std_logic;
  signal product   : std_logic_vector(15 downto 0);
  signal mul_label : std_logic_vector(3 downto 0);
  signal kept, show_sum : std_logic;
begin
  mul_asked <= in_valid and in_times;
  mul_taken <= out_ready and not show_sum;

  multiplier : entity work.serial_multiplier
    generic map (
      WIDTH => 8
    )
    port map (
      clk         => clk,
      rst         => rst,
      in_valid    => mul_asked,
      in_ready    => mul_ready,
      in_a        => in_a,
      in_b        => in_b,
      out_valid   => mul_done,
      out_ready   => mul_taken,
      out_product => product
    );

  -- A finished product goes first, unless a sum was already on offer in the last clock.
  show_sum  <= in_valid and not in_times and (kept or not mul_done);
  in_ready  <= mul_ready when in_times = '1' else (show_sum and out_ready);
  out_valid <= show_sum or mul_done;
  out_label <= in_label when show_sum = '1' else mul_label;
  out_value <= std_logic_vector(resize(unsigned(in_a), 16) + resize(unsigned(in_b), 16))
               when show_sum = '1' else product;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        kept <= '0';
      else
        kept <= show_sum and not out_ready;
      end if;
      if mul_asked = '1' and mul_ready = '1' then
        mul_label <= in_label;
      end if;
    end if;
  end process;
  -- end:body
end architecture;
