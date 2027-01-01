-- The synchronous FIFO under OSVVM, with a coverage model that chooses the next stimulus and with OSVVM's scoreboard.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
library osvvm;
context osvvm.OsvvmContext;
-- listing:scoreboard
use osvvm.ScoreboardPkg_slv.all;
-- end:scoreboard

entity steered_bench is
  generic (SEED : positive := 7; STEERED, LONG_RUNS : boolean := true);
end entity;

architecture test of steered_bench is
  constant PERIOD : time := 10 ns;
  constant LIMIT  : time := 200_000 * PERIOD;
  constant DEPTH  : positive := 8;

  signal clk, rst : std_logic := '1';
  signal in_valid, in_ready, out_valid, out_ready : std_logic := '0';
  signal in_data, out_data : std_logic_vector(7 downto 0) := (others => '0');
  signal count : unsigned(3 downto 0);

  -- listing:names
  signal flags_id       : AlertLogIDType;
  signal words          : ScoreboardIDType;
  signal moves, streaks : CoverageIDType;
  -- end:names
  signal waiting : boolean := false;
  signal done    : BarrierType;
begin
  CreateClock(clk, PERIOD);
  CreateReset(rst, '1', clk, 3 * PERIOD, 1 ns);

  dut : entity work.fifo
    generic map (ADDR_BITS => 3, WIDTH => 8)
    port map (
      clk => clk, rst => rst,
      in_valid => in_valid, in_ready => in_ready, in_data => in_data,
      out_valid => out_valid, out_ready => out_ready, out_data => out_data,
      count => count);

  control : process
    variable cov : CoverageIDType;
  begin
    SetTestName("fifo_steered");
    flags_id <= NewID("Flags");
    words    <= NewID("Words");
    -- listing:model
    cov := NewID("Moves");
    -- words inside, a word is offered, a word is taken
    AddCross(cov, 1, GenBin(0, DEPTH), GenBin(0, 1), GenBin(0, 1));
    moves <= cov;
    -- end:model
    -- listing:streaks
    cov := NewID("Streaks");
    AddBins(cov, 1, GenBin(1, 7, 1) & GenBin(8, 31, 1) & GenBin(32, 64, 1));
    streaks <= cov;
    -- end:streaks
    SetAlertStopCount(ERROR, 5);
    SetLogEnable(PASSED, false);
    -- listing:finish
    WaitForBarrier(done, LIMIT);
    WriteBin(moves);
    WriteBin(streaks);
    AffirmIf(flags_id, Empty(words), "words left in the scoreboard: " & to_string(GetFifoCount(words)));
    EndOfTestReports(TimeOut => now >= LIMIT);
    finish(GetAlertCount);
    -- end:finish
  end process;

  -- listing:monitor
  monitor : process (clk)
    variable level, streak : natural := 0;
  begin
    if rising_edge(clk) and rst = '0' then
      level := GetFifoCount(words);
      ICover(moves, (level, to_integer(in_valid), to_integer(out_ready)));
      if out_valid = '1' and out_ready = '1' then
        Check(words, out_data);
      end if;
      if in_valid = '1' and in_ready = '1' then
        Push(words, in_data);
      end if;
      waiting <= in_valid = '1' and in_ready = '0';
      if in_valid = '1' and in_ready = '1' and out_valid = '1' and out_ready = '1' then
        streak := streak + 1;
      elsif streak > 0 then
        ICover(streaks, streak);
        streak := 0;
      end if;
    end if;
  end process;
  -- end:monitor

  flags : process (clk)
    variable level : natural;
  begin
    if falling_edge(clk) and rst = '0' then
      level := GetFifoCount(words);
      AffirmIf(flags_id, (in_ready = '1') = (level < DEPTH),
               "in_ready is " & to_string(in_ready) & " with " & to_string(level) & " words inside");
      AffirmIf(flags_id, (out_valid = '1') = (level > 0),
               "out_valid is " & to_string(out_valid) & " with " & to_string(level) & " words inside");
    end if;
  end process;

  director : process
    variable random : RandomPType;
    variable target : integer_vector(1 to 3);
    variable cycles, offers, takes, length : natural := 0;

    -- listing:cycle
    procedure cycle(offer, take : boolean) is
    begin
      if not waiting then
        in_valid <= '1' when offer else '0';
        in_data  <= random.RandSlv(8);
      end if;
      out_ready <= '1' when take else '0';
      wait until falling_edge(clk);
      cycles := cycles + 1;
    end procedure;
    -- end:cycle

    -- listing:travel
    procedure travel(level : natural; quiet : boolean) is
    begin
      while GetFifoCount(words) /= level or (quiet and waiting) loop
        if GetFifoCount(words) < level then
          cycle(offer => true, take => false);
        else
          cycle(offer => false, take => true);
        end if;
      end loop;
    end procedure;
    -- end:travel
  begin
    -- listing:seeds
    random.InitSeed("director " & to_string(SEED));
    wait for 0 ns;
    InitSeed(moves, "moves " & to_string(SEED));
    InitSeed(streaks, "streaks " & to_string(SEED));
    -- end:seeds
    wait until falling_edge(clk) and rst = '0';
    if STEERED then
      -- listing:steer
      while not IsCovered(moves) loop
        target := GetRandPoint(moves);
        travel(target(1), quiet => target(2) = 0);
        cycle(offer => target(2) = 1, take => target(3) = 1);
      end loop;
      -- end:steer
    else
      -- listing:random
      while not IsCovered(moves) loop
        if cycles mod 50 = 0 then
          offers := random.DistValInt(((20, 1), (50, 1), (100, 1)));
          takes  := random.DistValInt(((20, 1), (50, 1), (100, 1)));
        end if;
        cycle(offer => random.RandInt(1, 100) <= offers, take => random.RandInt(1, 100) <= takes);
      end loop;
      -- end:random
    end if;
    log("all moves seen after " & to_string(cycles) & " cycles");
    if LONG_RUNS then
      -- listing:steer_streaks
      while not IsCovered(streaks) loop
        length := GetRandPoint(streaks);
        travel(DEPTH / 2, quiet => true);
        for i in 1 to length loop
          cycle(offer => true, take => true);
        end loop;
        cycle(offer => false, take => false);
      end loop;
      -- end:steer_streaks
      log("all streaks seen after " & to_string(cycles) & " cycles");
    end if;
    travel(0, quiet => true);
    WaitForBarrier(done);
    wait;
  end process;
end architecture;
