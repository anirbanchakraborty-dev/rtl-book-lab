module cover_tb;
  bit side;

  covergroup sides;
    side_cp: coverpoint side {bins left = {0}; bins right = {1};}
  endgroup

  initial begin
    static sides seen = new();
    side = 1'b0;
    seen.sample();
    $display("pass: one side seen");
    $finish;
  end
endmodule
