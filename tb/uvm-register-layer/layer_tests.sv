// Six tests of the timer that name registers. Only one of them names an address.
`include "uvm_macros.svh"

package layer_tests;
  import uvm_pkg::*;
  import apb_parts::*;
  import timer_regs::*;

  // listing:env
  class layer_env extends uvm_env;
    `uvm_component_utils(layer_env)
    apb_driver driver;
    apb_monitor monitor;
    uvm_sequencer #(apb_item) sequencer;
    timer_block regs;
    apb_adapter adapter;
    uvm_reg_predictor #(apb_item) predictor;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      driver = apb_driver::type_id::create("driver", this);
      monitor = apb_monitor::type_id::create("monitor", this);
      sequencer = new("sequencer", this);
      predictor = new("predictor", this);
      adapter = apb_adapter::type_id::create("adapter");
      regs = timer_block::type_id::create("regs");
      regs.build();
    endfunction

    function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
      regs.default_map.set_sequencer(sequencer, adapter);  // the way out, for reads and writes by name
      regs.default_map.set_auto_predict(0);
      monitor.ap.connect(predictor.bus_in);  // the way back, for everything seen on the bus
      predictor.map = regs.default_map;
      predictor.adapter = adapter;
    endfunction
  endclass
  // end:env

  class layer_test extends uvm_test;
    `uvm_component_utils(layer_test)
    layer_env env;
    virtual apb_if bus;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      env = layer_env::type_id::create("env", this);
      if (!uvm_config_db#(virtual apb_if)::get(this, "", "bus", bus)) `uvm_fatal("TEST", "no bus")
    endfunction

    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      @(negedge bus.rst);
      env.regs.reset();
      stimulus();
      phase.drop_objection(this);
    endtask

    virtual task stimulus();
    endtask

    function void expect_value(string what, uvm_reg_data_t found, uvm_reg_data_t expected);
      if (found != expected) `uvm_error("VALUE", $sformatf("%s is %0h, expected %0h", what, found, expected))
    endfunction

    function void expect_status(string what, uvm_status_e found, uvm_status_e expected);
      if (found != expected) `uvm_error("STATUS", $sformatf("%s: %s", what, found.name()))
    endfunction
  endclass

  // listing:names
  class names_test extends layer_test;
    `uvm_component_utils(names_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task stimulus();
      uvm_status_e status;
      uvm_reg_data_t data;
      env.regs.PERIOD.write(status, 'h1234);
      env.regs.PERIOD.read(status, data);
      expect_value("PERIOD", data, 'h1234);

      env.regs.PERIOD.set('h0055);
      expect_value("the mirror after set", env.regs.PERIOD.get_mirrored_value(), 'h1234);
      env.regs.PERIOD.update(status);
      env.regs.PERIOD.read(status, data);
      expect_value("PERIOD after update", data, 'h0055);
      expect_value("the mirror after update", env.regs.PERIOD.get_mirrored_value(), 'h0055);
    endtask
  endclass
  // end:names

  // listing:ready
  class ready_test extends layer_test;
    `uvm_component_utils(ready_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task stimulus();
      uvm_reg_hw_reset_seq resets = uvm_reg_hw_reset_seq::type_id::create("resets");
      uvm_reg_bit_bash_seq bits = uvm_reg_bit_bash_seq::type_id::create("bits");
      resets.model = env.regs;
      resets.start(null);
      uvm_resource_db#(bit)::set({"REG::", env.regs.COUNT.get_full_name()}, "NO_REG_BIT_BASH_TEST", 1);
      uvm_resource_db#(bit)::set({"REG::", env.regs.IDENT.get_full_name()}, "NO_REG_BIT_BASH_TEST", 1);
      bits.model = env.regs;
      bits.start(null);
    endtask
  endclass
  // end:ready

  // listing:doors
  class doors_test extends layer_test;
    `uvm_component_utils(doors_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task stimulus();
      uvm_status_e status;
      uvm_reg_access_seq doors = uvm_reg_access_seq::type_id::create("doors");
      uvm_reg_single_access_seq one = uvm_reg_single_access_seq::type_id::create("one");
      uvm_resource_db#(bit)::set({"REG::", env.regs.COUNT.get_full_name()}, "NO_REG_ACCESS_TEST", 1);
      uvm_resource_db#(bit)::set({"REG::", env.regs.STATUS.get_full_name()}, "NO_REG_ACCESS_TEST", 1);
      uvm_resource_db#(bit)::set({"REG::", env.regs.IDENT.get_full_name()}, "NO_REG_ACCESS_TEST", 1);
      doors.model = env.regs;
      doors.start(null);
      // The sequence above starts from ffff, whose two bytes are equal. Start once from 1234 as well.
      env.regs.PERIOD.write(status, 'h1234);
      one.rg = env.regs.PERIOD;
      one.start(null);
    endtask
  endclass
  // end:doors

  // listing:walk
  class walk_test extends layer_test;
    `uvm_component_utils(walk_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task stimulus();
      uvm_status_e status;
      uvm_reg writable[3] = '{env.regs.CONTROL, env.regs.PERIOD, env.regs.STATUS};
      uvm_reg stable[3] = '{env.regs.CONTROL, env.regs.PERIOD, env.regs.IDENT};
      repeat (60) begin
        writable[$urandom_range(2)].write(status, uvm_reg_data_t'($urandom));
        foreach (stable[i]) stable[i].mirror(status, UVM_CHECK);
      end
    endtask
  endclass
  // end:walk

  // listing:others
  class others_test extends layer_test;
    `uvm_component_utils(others_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task stimulus();
      uvm_status_e status;
      apb_write_sequence other = apb_write_sequence::type_id::create("other");
      repeat (20) begin
        other.address = 'h04;
        other.data = $urandom_range('hffff);
        other.start(env.sequencer);
        expect_value("the mirror", env.regs.PERIOD.get_mirrored_value(), uvm_reg_data_t'(other.data));
        env.regs.PERIOD.mirror(status, UVM_CHECK);
      end
    endtask
  endclass
  // end:others

  // listing:refused
  class refused_test extends layer_test;
    `uvm_component_utils(refused_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    task stimulus();
      uvm_status_e status;
      env.regs.CONTROL.write(status, 'h2);
      expect_status("a write to CONTROL", status, UVM_IS_OK);
      env.regs.IDENT.write(status, 1);
      expect_status("a write to IDENT", status, UVM_NOT_OK);
    endtask
  endclass
  // end:refused
endpackage
