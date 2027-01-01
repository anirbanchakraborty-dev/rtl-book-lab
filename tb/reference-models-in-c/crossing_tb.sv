// How long a model takes that is called for every byte, and one that is called once.
module crossing_tb;
  // listing:import
  import "DPI-C" function int crc_of(input byte unsigned message[]);
  // end:import
  import "DPI-C" function int crc_add(input int value, input int data);
  import "DPI-C" function int microseconds();

  localparam int BYTES = 4_000_000;

  byte unsigned message[];
  int value, whole, begun, one_by_one, at_once;

  initial begin
    message = new[9];
    foreach (message[i]) message[i] = 8'h31 + 8'(i);
    if (crc_of(message) != 32'hcbf4_3926) $fatal(1, "the check value is %h", crc_of(message));

    message = new[BYTES];
    foreach (message[i]) message[i] = 8'($urandom);

    begun = microseconds();
    value = 0;
    foreach (message[i]) value = crc_add(value, int'(message[i]));
    one_by_one = microseconds() - begun;

    begun = microseconds();
    whole = crc_of(message);
    at_once = microseconds() - begun;

    if (value != whole) $fatal(1, "%h is not %h", value, whole);
    $display("pass: %0d bytes, one by one %0d us, at once %0d us", BYTES, one_by_one, at_once);
    $finish;
  end
endmodule
