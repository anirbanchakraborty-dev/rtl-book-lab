library ieee;
use ieee.std_logic_1164.all;

entity half_buffer is
  generic (
    WIDTH : positive := 8
  );
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    in_valid  : in  std_logic;
    in_ready  : out std_logic;
    in_data   : in  std_logic_vector(WIDTH - 1 downto 0);
    out_valid : out std_logic;
    out_ready : in  std_logic;
    out_data  : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of half_buffer is
begin

  -- region: body
  in_ready <= not out_valid;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        out_valid <= '0';
      elsif out_valid = '1' then
        out_valid <= not out_ready;
      else
        out_valid <= in_valid;
      end if;
      if in_ready = '1' then
        out_data <= in_data;
      end if;
    end if;
  end process;
  -- endregion: body

end architecture;
