-- The same stage with one plain port per signal.
library ieee;
use ieee.std_logic_1164.all;

entity dut is
  port (
    s_valid : in  std_logic;
    s_data  : in  std_logic_vector(7 downto 0);
    s_ready : out std_logic;
    m_valid : out std_logic;
    m_data  : out std_logic_vector(7 downto 0);
    m_ready : in  std_logic
  );
end entity;

architecture rtl_view of dut is
begin
  m_valid <= s_valid;
  m_data  <= not s_data;
  s_ready <= m_ready;
end architecture;
