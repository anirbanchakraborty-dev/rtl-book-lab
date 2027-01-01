// The registers of the timer as UVM sees them, and the adapter to the APB agent.
`include "uvm_macros.svh"

package timer_regs;
  import uvm_pkg::*;
  import apb_parts::*;

  // listing:register
  class control_reg extends uvm_reg;
    `uvm_object_utils(control_reg)
    uvm_reg_field enable, irq_enable;

    function new(string name = "control_reg");
      super.new(name, 32, UVM_NO_COVERAGE);
    endfunction

    virtual function void build();
      enable = uvm_reg_field::type_id::create("enable");
      irq_enable = uvm_reg_field::type_id::create("irq_enable");
      //                   size lsb access volatile reset has_reset is_rand alone
      enable.configure(this, 1, 0, "RW", 0, 0, 1, 1, 0);
      irq_enable.configure(this, 1, 1, "RW", 0, 0, 1, 1, 0);
    endfunction
  endclass
  // end:register

  // A register with a single field, which starts at bit 0.
  class single_reg extends uvm_reg;
    `uvm_object_utils(single_reg)
    uvm_reg_field value;

    function new(string name = "single_reg");
      super.new(name, 32, UVM_NO_COVERAGE);
    endfunction

    function void describe(int unsigned size, string access, bit changes, uvm_reg_data_t reset);
      value = uvm_reg_field::type_id::create("value");
      value.configure(this, size, 0, access, changes, reset, 1, 1, 0);
    endfunction
  endclass

  // listing:block
  class timer_block extends uvm_reg_block;
    `uvm_object_utils(timer_block)
    control_reg CONTROL;
    single_reg PERIOD, COUNT, STATUS, IDENT;

    function new(string name = "timer_block");
      super.new(name, UVM_NO_COVERAGE);
    endfunction

    function single_reg single(string name, int unsigned size, string access, bit changes, uvm_reg_data_t reset);
      single = single_reg::type_id::create(name);
      single.configure(this);
      single.describe(size, access, changes, reset);
    endfunction

    virtual function void build();
      CONTROL = control_reg::type_id::create("CONTROL");
      CONTROL.configure(this);
      CONTROL.build();
      PERIOD = single("PERIOD", 16, "RW", 0, 'hffff);
      COUNT = single("COUNT", 16, "RO", 1, 'hffff);
      STATUS = single("STATUS", 1, "W1C", 1, 0);
      IDENT = single("IDENT", 32, "RO", 0, 'h5449_4d31);

      default_map = create_map("default_map", 0, 4, UVM_LITTLE_ENDIAN);
      default_map.add_reg(CONTROL, 'h00, "RW");
      default_map.add_reg(PERIOD, 'h04, "RW");
      default_map.add_reg(COUNT, 'h08, "RO");
      default_map.add_reg(STATUS, 'h0c, "RW");
      default_map.add_reg(IDENT, 'h10, "RO");

      add_hdl_path("layer_tb.dut.registers");
      CONTROL.add_hdl_path('{'{"irq_enable", 1, 1}, '{"enable", 0, 1}});
      PERIOD.add_hdl_path('{'{"period", 0, 16}});
      lock_model();
    endfunction
  endclass
  // end:block

  // listing:adapter
  class apb_adapter extends uvm_reg_adapter;
    `uvm_object_utils(apb_adapter)

    function new(string name = "apb_adapter");
      super.new(name);
    endfunction

    virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
      apb_item item = apb_item::type_id::create("item");
      item.write = rw.kind == UVM_WRITE;
      item.address = rw.addr[7:0];
      item.data = rw.data[31:0];
      return item;
    endfunction

    virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
      apb_item item;
      if (!$cast(item, bus_item)) `uvm_fatal("ADAPTER", "this is not an APB transfer")
      rw.kind = item.write ? UVM_WRITE : UVM_READ;
      rw.addr = uvm_reg_addr_t'(item.address);
      rw.data = uvm_reg_data_t'(item.data);
      rw.status = item.error ? UVM_NOT_OK : UVM_IS_OK;
    endfunction
  endclass
  // end:adapter
endpackage
