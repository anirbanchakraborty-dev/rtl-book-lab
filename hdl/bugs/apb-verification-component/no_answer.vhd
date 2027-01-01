-- Planted bug: A write to a full box gets no answer until there is room.
library ieee;
use ieee.std_logic_1164.all;

entity mailbox_side is
  port (
    psel       : in  std_logic;
    penable    : in  std_logic;
    pwrite     : in  std_logic;
    paddr      : in  std_logic_vector(3 downto 0);
    pwdata     : in  std_logic_vector(15 downto 0);
    pready     : out std_logic;
    prdata     : out std_logic_vector(15 downto 0);
    pslverr    : out std_logic;

    put_valid  : out std_logic;
    put_ready  : in  std_logic;
    put_data   : out std_logic_vector(15 downto 0);
    take_valid : in  std_logic;
    take_ready : out std_logic;
    take_data  : in  std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of mailbox_side is
  -- listing:side
  signal access_phase, at_word, at_status, refused : std_logic;
begin
  access_phase <= psel and penable;
  at_word      <= '1' when paddr = x"0" else '0';
  at_status    <= '1' when paddr = x"4" else '0';
  refused      <= not (at_word and put_ready) when pwrite = '1' else
                  not (at_status or (at_word and take_valid));

  pready       <= not (pwrite and at_word) or put_ready;
  pslverr      <= access_phase and refused;
  put_valid    <= access_phase and pwrite and at_word;
  put_data     <= pwdata;
  take_ready   <= access_phase and not pwrite and at_word;

  process (all)
  begin
    prdata <= (others => '0');
    if access_phase = '1' and pwrite = '0' then
      if at_status = '1' then
        prdata(1 downto 0) <= put_ready & take_valid;
      elsif refused = '0' then
        prdata <= take_data;
      end if;
    end if;
  end process;
  -- end:side
end architecture;
