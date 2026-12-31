// Starts the test of phase_tests, and looks into the diary again after the test. There is no design.
module phase_tb;
  import uvm_pkg::*;
  import phase_tests::*;

  // listing:after
  initial begin
    uvm_root root;
    root = uvm_root::get();
    root.finish_on_completion = 0;  // run_test comes back instead of ending the program
    run_test();
    #3us;
    foreach (diary[i])
      if (diary[i] == "never left") $error("a component outlived the run phase");
    $finish;
  end
  // end:after
endmodule
