-- Two programs send each other words, each over an APB bus of its own.
library ieee;
use ieee.std_logic_1164.all;

entity apb_mailbox is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;

    a_psel    : in  std_logic;
    a_penable : in  std_logic;
    a_pwrite  : in  std_logic;
    a_paddr   : in  std_logic_vector(3 downto 0);
    a_pwdata  : in  std_logic_vector(15 downto 0);
    a_pready  : out std_logic;
    a_prdata  : out std_logic_vector(15 downto 0);
    a_pslverr : out std_logic;

    b_psel    : in  std_logic;
    b_penable : in  std_logic;
    b_pwrite  : in  std_logic;
    b_paddr   : in  std_logic_vector(3 downto 0);
    b_pwdata  : in  std_logic_vector(15 downto 0);
    b_pready  : out std_logic;
    b_prdata  : out std_logic_vector(15 downto 0);
    b_pslverr : out std_logic
  );
end entity;

architecture rtl of apb_mailbox is
  signal a_to_b_in_valid, a_to_b_in_ready, a_to_b_out_valid, a_to_b_out_ready : std_logic;
  signal a_to_b_in_data, a_to_b_out_data : std_logic_vector(15 downto 0);
  signal b_to_a_in_valid, b_to_a_in_ready, b_to_a_out_valid, b_to_a_out_ready : std_logic;
  signal b_to_a_in_data, b_to_a_out_data : std_logic_vector(15 downto 0);
begin
  side_a : entity work.mailbox_side
    port map (
      psel       => a_psel,
      penable    => a_penable,
      pwrite     => a_pwrite,
      paddr      => a_paddr,
      pwdata     => a_pwdata,
      pready     => a_pready,
      prdata     => a_prdata,
      pslverr    => a_pslverr,
      put_valid  => a_to_b_in_valid,
      put_ready  => a_to_b_in_ready,
      put_data   => a_to_b_in_data,
      take_valid => b_to_a_out_valid,
      take_ready => b_to_a_out_ready,
      take_data  => b_to_a_out_data
    );

  side_b : entity work.mailbox_side
    port map (
      psel       => b_psel,
      penable    => b_penable,
      pwrite     => b_pwrite,
      paddr      => b_paddr,
      pwdata     => b_pwdata,
      pready     => b_pready,
      prdata     => b_prdata,
      pslverr    => b_pslverr,
      put_valid  => b_to_a_in_valid,
      put_ready  => b_to_a_in_ready,
      put_data   => b_to_a_in_data,
      take_valid => a_to_b_out_valid,
      take_ready => a_to_b_out_ready,
      take_data  => a_to_b_out_data
    );

  box_a_to_b : entity work.fifo
    generic map (ADDR_BITS => 3, WIDTH => 16)
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => a_to_b_in_valid,
      in_ready  => a_to_b_in_ready,
      in_data   => a_to_b_in_data,
      out_valid => a_to_b_out_valid,
      out_ready => a_to_b_out_ready,
      out_data  => a_to_b_out_data,
      count     => open
    );

  box_b_to_a : entity work.fifo
    generic map (ADDR_BITS => 3, WIDTH => 16)
    port map (
      clk       => clk,
      rst       => rst,
      in_valid  => b_to_a_in_valid,
      in_ready  => b_to_a_in_ready,
      in_data   => b_to_a_in_data,
      out_valid => b_to_a_out_valid,
      out_ready => b_to_a_out_ready,
      out_data  => b_to_a_out_data,
      count     => open
    );
end architecture;
