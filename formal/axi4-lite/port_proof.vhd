-- The port between five channels and any register block: `value` and `refused` may be anything.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity port_proof is
  port (
    clk     : in std_logic;
    rst     : in std_logic;
    awvalid : in std_logic;
    awaddr  : in std_logic_vector(7 downto 0);
    wvalid  : in std_logic;
    wdata   : in std_logic_vector(31 downto 0);
    wstrb   : in std_logic_vector(3 downto 0);
    bready  : in std_logic;
    arvalid : in std_logic;
    araddr  : in std_logic_vector(7 downto 0);
    rready  : in std_logic;
    value   : in std_logic_vector(31 downto 0);
    refused : in std_logic
  );
end entity;

architecture rules of port_proof is
  signal awready, wready, bvalid, arready, rvalid, writing, write : std_logic;
  signal bresp, rresp        : std_logic_vector(1 downto 0);
  signal rdata, data         : std_logic_vector(31 downto 0);
  signal address             : std_logic_vector(7 downto 0);
  signal strobe              : std_logic_vector(3 downto 0);
  signal write_half, last_write : std_logic_vector(35 downto 0);
  signal read_answer         : std_logic_vector(33 downto 0);
  signal last_awaddr, last_araddr : std_logic_vector(7 downto 0);

  signal started : std_logic := '0';

  -- Taken from the channel, and not answered yet.
  signal addresses, datas, reads : unsigned(1 downto 0);

  signal write_complete, write_possible, read_possible, read_turn : boolean;
  signal was_writing, was_reading, write_passed, read_passed      : boolean := false;
  signal was_refused : std_logic;
  signal was_value   : std_logic_vector(31 downto 0);

  signal never_too_many, answer_has_request, write_is_right, read_is_right : boolean;
  signal write_answered, read_answered, only_allowed_writes               : boolean;
  signal write_gets_a_turn, read_gets_a_turn                              : boolean;

  function one(step : std_logic) return unsigned is
  begin
    return unsigned'('0' & step);
  end function;

  default clock is rising_edge(clk);
begin

  started <= '1' when rising_edge(clk);
  assume always started = '1' or rst = '1';

  dut : entity work.axil_port
    port map (
      clk     => clk,
      rst     => rst,
      awvalid => awvalid,
      awready => awready,
      awaddr  => awaddr,
      wvalid  => wvalid,
      wready  => wready,
      wdata   => wdata,
      wstrb   => wstrb,
      bvalid  => bvalid,
      bready  => bready,
      bresp   => bresp,
      arvalid => arvalid,
      arready => arready,
      araddr  => araddr,
      rvalid  => rvalid,
      rready  => rready,
      rdata   => rdata,
      rresp   => rresp,
      writing => writing,
      write   => write,
      address => address,
      data    => data,
      strobe  => strobe,
      value   => value,
      refused => refused
    );

  write_half  <= wstrb & wdata;
  read_answer <= rresp & rdata;

  -- listing:channels
  aw : entity work.axil_channel
    generic map (8, false)
    port map (clk, rst, awvalid, awready, awaddr);
  w : entity work.axil_channel
    generic map (36, false)
    port map (clk, rst, wvalid, wready, write_half);
  b : entity work.axil_channel
    generic map (2, true)
    port map (clk, rst, bvalid, bready, bresp);
  ar : entity work.axil_channel
    generic map (8, false)
    port map (clk, rst, arvalid, arready, araddr);
  r : entity work.axil_channel
    generic map (34, true)
    port map (clk, rst, rvalid, rready, read_answer);
  -- end:channels

  -- listing:count
  process (clk)
  begin
    if rising_edge(clk) then
      addresses <= addresses + one(awvalid and awready) - one(bvalid and bready);
      datas     <= datas + one(wvalid and wready) - one(bvalid and bready);
      reads     <= reads + one(arvalid and arready) - one(rvalid and rready);
      if rst = '1' then
        addresses <= "00";
        datas     <= "00";
        reads     <= "00";
      end if;
      if awvalid = '1' and awready = '1' then
        last_awaddr <= awaddr;
      end if;
      if wvalid = '1' and wready = '1' then
        last_write <= write_half;
      end if;
      if arvalid = '1' and arready = '1' then
        last_araddr <= araddr;
      end if;
    end if;
  end process;

  write_complete <= addresses > one(bvalid) and datas > one(bvalid);
  write_possible <= write_complete and (bvalid = '0' or bready = '1');
  read_possible  <= reads > one(rvalid) and (rvalid = '0' or rready = '1');
  read_turn      <= read_possible and writing = '0';
  -- end:count

  process (clk)
  begin
    if rising_edge(clk) then
      was_writing  <= rst = '0' and writing = '1';
      was_reading  <= rst = '0' and read_turn;
      write_passed <= rst = '0' and write_possible and writing = '0';
      read_passed  <= rst = '0' and read_possible and writing = '1';
      was_refused  <= refused;
      was_value    <= value;
    end if;
  end process;

  -- listing:rules
  never_too_many <= started = '0' or rst = '1' or (addresses <= 2 and datas <= 2 and reads <= 2);
  answer_has_request <= rst = '1' or
                        ((bvalid = '0' or (addresses /= 0 and datas /= 0)) and (rvalid = '0' or reads /= 0));
  write_is_right <= rst = '1' or writing = '0' or
                    (write_possible and address = last_awaddr and (strobe & data) = last_write);
  read_is_right  <= rst = '1' or not read_turn or address = last_araddr;
  write_answered <= not was_writing or (bvalid = '1' and bresp = (was_refused & '0'));
  read_answered  <= not was_reading or
                    (rvalid = '1' and rresp = (was_refused & '0') and rdata = was_value);
  only_allowed_writes <= write = (writing and not refused);
  write_gets_a_turn   <= rst = '1' or not write_passed or not write_possible or writing = '1';
  read_gets_a_turn    <= rst = '1' or not read_passed or not read_possible or writing = '0';

  too_many       : assert always never_too_many;
  has_request    : assert always answer_has_request;
  right_write    : assert always write_is_right;
  right_read     : assert always read_is_right;
  answered_write : assert always write_answered;
  answered_read  : assert always read_answered;
  allowed_write  : assert always only_allowed_writes;
  write_turn     : assert always write_gets_a_turn;
  read_turns     : assert always read_gets_a_turn;
  -- end:rules

end architecture;
