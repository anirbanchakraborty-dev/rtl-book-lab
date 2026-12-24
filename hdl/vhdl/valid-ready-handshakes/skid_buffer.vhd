library ieee;
use ieee.std_logic_1164.all;

entity skid_buffer is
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

architecture rtl of skid_buffer is
  signal spare_full : std_logic;
  signal spare      : std_logic_vector(WIDTH - 1 downto 0);
  signal move       : std_logic;
begin

  -- region: body
  in_ready <= not spare_full;
  move     <= not out_valid or out_ready;

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        out_valid  <= '0';
        spare_full <= '0';
      elsif move = '1' then
        out_valid  <= spare_full or in_valid;
        spare_full <= '0';
      elsif in_valid = '1' then
        spare_full <= '1';
      end if;
      if move = '1' then
        if spare_full = '1' then
          out_data <= spare;
        else
          out_data <= in_data;
        end if;
      end if;
      if in_ready = '1' then
        spare <= in_data;
      end if;
    end if;
  end process;
  -- endregion: body

end architecture;
