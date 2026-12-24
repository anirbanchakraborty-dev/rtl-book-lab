// UVM register layer over a small bus agent.
interface bus_if (input logic clk);
  logic       rst, valid, write, addr;
  logic [7:0] wdata, rdata;
endinterface

package tb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class bus_item extends uvm_sequence_item;
    `uvm_object_utils(bus_item)
    bit       write;
    bit       addr;
    bit [7:0] data;
    function new(string name = "bus_item");
      super.new(name);
    endfunction
  endclass

  class bus_driver extends uvm_driver #(bus_item);
    `uvm_component_utils(bus_driver)
    virtual bus_if vif;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
      vif.valid <= 1'b0;
      forever begin
        seq_item_port.get_next_item(req);
        @(negedge vif.clk);
        vif.valid <= 1'b1;
        vif.write <= req.write;
        vif.addr  <= req.addr;
        vif.wdata <= req.data;
        @(posedge vif.clk);
        if (!req.write) req.data = vif.rdata;
        @(negedge vif.clk);
        vif.valid <= 1'b0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class bus_adapter extends uvm_reg_adapter;
    `uvm_object_utils(bus_adapter)
    function new(string name = "bus_adapter");
      super.new(name);
      supports_byte_enable = 0;
      provides_responses = 0;
    endfunction

    function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
      bus_item item = bus_item::type_id::create("item");
      item.write = (rw.kind == UVM_WRITE);
      item.addr  = rw.addr[0];
      item.data  = rw.data[7:0];
      return item;
    endfunction

    function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
      tb_pkg::bus_item item;
      if (!$cast(item, bus_item)) `uvm_fatal("ADAPT", "wrong item type")
      rw.kind   = item.write ? UVM_WRITE : UVM_READ;
      rw.addr   = item.addr;
      rw.data   = item.data;
      rw.status = UVM_IS_OK;
    endfunction
  endclass

  class byte_reg extends uvm_reg;
    `uvm_object_utils(byte_reg)
    uvm_reg_field value;
    function new(string name = "byte_reg");
      super.new(name, 8, UVM_NO_COVERAGE);
    endfunction

    function void build();
      value = uvm_reg_field::type_id::create("value");
      // parent, size, lsb, access, volatile, reset, has_reset, is_rand, individually_accessible
      value.configure(this, 8, 0, "RW", 0, 8'h00, 1, 0, 1);
    endfunction
  endclass

  class reg_block extends uvm_reg_block;
    `uvm_object_utils(reg_block)
    byte_reg ctrl, data;
    function new(string name = "reg_block");
      super.new(name, UVM_NO_COVERAGE);
    endfunction

    function void build();
      ctrl = byte_reg::type_id::create("ctrl");
      ctrl.configure(this);
      ctrl.build();
      data = byte_reg::type_id::create("data");
      data.configure(this);
      data.build();
      default_map = create_map("map", 0, 1, UVM_LITTLE_ENDIAN);
      default_map.add_reg(ctrl, 0, "RW");
      default_map.add_reg(data, 1, "RW");
      lock_model();
    endfunction
  endclass

  class reg_test extends uvm_test;
    `uvm_component_utils(reg_test)
    bus_driver                driver;
    uvm_sequencer #(bus_item) sequencer;
    bus_adapter               adapter;
    reg_block                 regs;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      driver    = bus_driver::type_id::create("driver", this);
      sequencer = uvm_sequencer#(bus_item)::type_id::create("sequencer", this);
      adapter   = bus_adapter::type_id::create("adapter");
      regs      = reg_block::type_id::create("regs");
      regs.build();
      if (!uvm_config_db#(virtual bus_if)::get(this, "", "vif", driver.vif))
        `uvm_fatal("NOVIF", "no bus interface")
    endfunction

    function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
      regs.default_map.set_sequencer(sequencer, adapter);
      regs.default_map.set_auto_predict(1);
    endfunction

    task write_then_check(uvm_reg register, bit [7:0] value);
      uvm_status_e   status;
      uvm_reg_data_t got;
      register.write(status, value);
      register.read(status, got);
      `uvm_info("TEST", $sformatf("%s wrote 0x%02h read 0x%02h", register.get_name(), value, got), UVM_LOW)
      // Reads again and compares with the model's mirrored value.
      register.write(status, value);
      register.mirror(status, UVM_CHECK);
    endtask

    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      @(negedge driver.vif.rst);
      write_then_check(regs.ctrl, 8'hA5);
      write_then_check(regs.data, 8'h3C);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

module top;
  import uvm_pkg::*;
  import tb_pkg::*;

  logic clk = 1'b0;
  always #5 clk = ~clk;

  bus_if bus (clk);
  regfile dut (.clk, .rst(bus.rst), .valid(bus.valid), .write(bus.write),
               .addr(bus.addr), .wdata(bus.wdata), .rdata(bus.rdata));

  initial begin
    bus.rst = 1'b1;
    repeat (2) @(negedge clk);
    bus.rst = 1'b0;
  end

  initial begin
    uvm_config_db#(virtual bus_if)::set(null, "uvm_test_top", "vif", bus);
    run_test("reg_test");
  end
endmodule
