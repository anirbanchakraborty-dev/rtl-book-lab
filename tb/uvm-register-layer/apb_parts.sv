// A small APB agent: the transfer, the driver and the monitor.
`include "uvm_macros.svh"

package apb_parts;
  import uvm_pkg::*;

  class apb_item extends uvm_sequence_item;
    bit write, error;
    bit [7:0] address;
    bit [31:0] data;
    `uvm_object_utils(apb_item)

    function new(string name = "apb_item");
      super.new(name);
    endfunction
  endclass

  class apb_driver extends uvm_driver #(apb_item);
    `uvm_component_utils(apb_driver)
    virtual apb_if bus;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(virtual apb_if)::get(this, "", "bus", bus)) `uvm_fatal("DRV", "no bus")
    endfunction

    task run_phase(uvm_phase phase);
      forever begin
        seq_item_port.get_next_item(req);
        bus.transfer(req.write, req.address, req.data, req.error);
        seq_item_port.item_done();
      end
    endtask
  endclass

  class apb_monitor extends uvm_monitor;
    `uvm_component_utils(apb_monitor)
    virtual apb_if bus;
    uvm_analysis_port #(apb_item) ap;

    function new(string name, uvm_component parent);
      super.new(name, parent);
      ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(virtual apb_if)::get(this, "", "bus", bus)) `uvm_fatal("MON", "no bus")
    endfunction

    task run_phase(uvm_phase phase);
      apb_item seen;
      forever begin
        @(posedge bus.clk);
        if (bus.psel && bus.penable && bus.pready && !bus.rst) begin
          seen = apb_item::type_id::create("seen");
          seen.write = bus.pwrite;
          seen.address = bus.paddr;
          seen.data = bus.pwrite ? bus.pwdata : bus.prdata;
          seen.error = bus.pslverr;
          ap.write(seen);
        end
      end
    endtask
  endclass

  // listing:direct
  class apb_write_sequence extends uvm_sequence #(apb_item);
    `uvm_object_utils(apb_write_sequence)
    bit [7:0] address;
    bit [31:0] data;

    function new(string name = "apb_write_sequence");
      super.new(name);
    endfunction

    task body();
      req = apb_item::type_id::create("req");
      start_item(req);
      req.write = 1;
      req.address = address;
      req.data = data;
      finish_item(req);
    endtask
  endclass
  // end:direct
endpackage
