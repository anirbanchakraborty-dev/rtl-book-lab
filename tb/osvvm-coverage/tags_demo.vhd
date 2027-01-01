-- Three replies that come back in another order, checked by a scoreboard with tags.
library ieee;
use ieee.std_logic_1164.all;
library osvvm;
context osvvm.OsvvmContext;
use osvvm.ScoreboardPkg_slv.all;

entity tags_demo is
  generic (USE_TAGS : boolean := true);
end entity;

architecture test of tags_demo is
begin
  -- listing:tags
  process
    constant replies : ScoreboardIDType := NewID("Replies");
  begin
    SetTestName("tags_demo");
    if USE_TAGS then
      Push(replies, "1", x"AA");
      Push(replies, "2", x"BB");
      Push(replies, "1", x"CC");
      Check(replies, "2", x"BB");
      Check(replies, "1", x"AA");
      Check(replies, "1", x"CC");
    else
      Push(replies, x"AA");
      Push(replies, x"BB");
      Push(replies, x"CC");
      Check(replies, x"BB");
      Check(replies, x"AA");
      Check(replies, x"CC");
    end if;
    AffirmIf(Empty(replies), "no reply is missing");
    EndOfTestReports;
    std.env.finish(GetAlertCount);
  end process;
  -- end:tags
end architecture;
