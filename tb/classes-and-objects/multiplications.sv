package multiplications;

  // listing:base
  class multiplication;
    static int made = 0;

    int number;
    logic [7:0] a, b;

    function new(input logic [7:0] a, input logic [7:0] b);
      this.a = a;
      this.b = b;
      made++;
      number = made;
    endfunction

    function logic [15:0] expected();
      return a * b;
    endfunction

    virtual function int patience();
      return 0;
    endfunction

    virtual function string text();
      return $sformatf("number %0d, %0d x %0d", number, a, b);
    endfunction

    virtual function multiplication copy();
      multiplication twin = new(a, b);
      return twin;
    endfunction
  endclass
  // end:base

  // listing:extended
  class slow_multiplication extends multiplication;
    int clocks;

    function new(input logic [7:0] a, input logic [7:0] b, input int clocks);
      super.new(a, b);
      this.clocks = clocks;
    endfunction

    virtual function int patience();
      return clocks;
    endfunction

    virtual function string text();
      return $sformatf("%s, taken after %0d clocks", super.text(), clocks);
    endfunction

    virtual function multiplication copy();
      slow_multiplication twin = new(a, b, clocks);
      return twin;
    endfunction
  endclass
  // end:extended

endpackage
