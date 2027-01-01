-- The functions of crc_model.cpp, as VHDL sees them.
-- listing:package
package crc_model is
  impure function crc_new return integer;
  attribute foreign of crc_new : function is "VHPIDIRECT ./model.so crc_new";

  impure function crc_start (model : integer) return integer;
  attribute foreign of crc_start : function is "VHPIDIRECT ./model.so crc_start";

  impure function crc_byte (model : integer; data : integer) return integer;
  attribute foreign of crc_byte : function is "VHPIDIRECT ./model.so crc_byte";

  impure function crc_value (model : integer) return integer;
  attribute foreign of crc_value : function is "VHPIDIRECT ./model.so crc_value";
end package;
-- end:package

-- The bodies are never run, since the simulator calls the C functions in their place.
package body crc_model is
  impure function crc_new return integer is
  begin
    report "crc_new is not linked" severity failure;
    return 0;
  end function;

  impure function crc_start (model : integer) return integer is
  begin
    report "crc_start is not linked" severity failure;
    return 0;
  end function;

  impure function crc_byte (model : integer; data : integer) return integer is
  begin
    report "crc_byte is not linked" severity failure;
    return 0;
  end function;

  impure function crc_value (model : integer) return integer is
  begin
    report "crc_value is not linked" severity failure;
    return 0;
  end function;
end package body;
