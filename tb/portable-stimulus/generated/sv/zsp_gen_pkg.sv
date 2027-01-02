package zsp_gen_pkg;
  import zsp_rt_pkg::*;
  import pssc_reg_pkg::*;

  typedef enum logic[1:0] {
    EXCLUSIVE = 2'd0,
    SHARED = 2'd1
  } alloc_access_mode_e;
  typedef enum logic[1:0] {
    RANDOM = 2'd0,
    OVERLAP = 2'd1,
    SAME_ADDRESS = 2'd2
  } alloc_share_mode_e;
  typedef enum logic[1:0] {
    DONT_SKIP = 2'd0,
    SKIP = 2'd1
  } alloc_skip_mode_e;
  typedef enum logic[1:0] {
    C = 2'd0,
    CPP = 2'd1,
    SV = 2'd2
  } target_language_e;
  typedef enum logic[1:0] {
    TRUNCATE = 2'd0,
    APPEND = 2'd1,
    READ = 2'd2
  } file_option_e;
  interface class import_api_if;
    pure virtual task reg_write(input bit [63:0] addr, input bit [63:0] data, input int size);
    pure virtual task reg_read(input bit [63:0] addr, output bit [63:0] data, input int size);
  endclass
  class pss_reg_bus_adapter implements pss_mem_if;
    import_api_if m_imp;

    virtual task write8(input addr_handle_t addr, input bit [7:0] data);
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_write(addr, 64'(data), 1);
    endtask

    virtual task read8(input addr_handle_t addr, output bit [7:0] data);
      bit [63:0] d;
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_read(addr, d, 1);
      data = d[7:0];
    endtask

    virtual task write16(input addr_handle_t addr, input bit [15:0] data);
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_write(addr, 64'(data), 2);
    endtask

    virtual task read16(input addr_handle_t addr, output bit [15:0] data);
      bit [63:0] d;
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_read(addr, d, 2);
      data = d[15:0];
    endtask

    virtual task write32(input addr_handle_t addr, input bit [31:0] data);
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_write(addr, 64'(data), 4);
    endtask

    virtual task read32(input addr_handle_t addr, output bit [31:0] data);
      bit [63:0] d;
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_read(addr, d, 4);
      data = d[31:0];
    endtask

    virtual task write64(input addr_handle_t addr, input bit [63:0] data);
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_write(addr, 64'(data), 8);
    endtask

    virtual task read64(input addr_handle_t addr, output bit [63:0] data);
      bit [63:0] d;
      if (m_imp == null) $fatal(1, "pss_reg_bus_adapter: no import_api_if bound");
      m_imp.reg_read(addr, d, 8);
      data = d[63:0];
    endtask
  endclass
    // ----- Register value layouts (packed structs). -----
    typedef struct packed {
      bit [10:0] unused_3;
      bit [4:0] to_send;
      bit [2:0] unused_2;
      bit [4:0] waiting;
      bit [3:0] unused_1;
      bit busy;
      bit lost;
      bit all_sent;   // no byte waits to be sent
      bit received;   // a byte is waiting to be read
    } status_s;
    // Field positions of status_s, for write_field/read_field.
    localparam reg_field_t STATUS_received = '{mask:64'h0000000000000001, shift:0};
    localparam reg_field_t STATUS_all_sent = '{mask:64'h0000000000000002, shift:1};
    localparam reg_field_t STATUS_lost     = '{mask:64'h0000000000000004, shift:2};
    localparam reg_field_t STATUS_busy     = '{mask:64'h0000000000000008, shift:3};
    localparam reg_field_t STATUS_unused_1 = '{mask:64'h00000000000000f0, shift:4};
    localparam reg_field_t STATUS_waiting  = '{mask:64'h0000000000001f00, shift:8};
    localparam reg_field_t STATUS_unused_2 = '{mask:64'h000000000000e000, shift:13};
    localparam reg_field_t STATUS_to_send  = '{mask:64'h00000000001f0000, shift:16};
    localparam reg_field_t STATUS_unused_3 = '{mask:64'h00000000ffe00000, shift:21};

    // ----- Register-group classes. -----
    class uart_regs_c;
      reg_c #(bit [31:0])          CONTROL;
      reg_c #(bit [31:0])          SPEED;
      reg_c #(status_s)            STATUS;
      reg_c #(bit [31:0])          DATA;

      function new(pss_mem_if bus, addr_handle_t base);
        CONTROL = new(bus, base + 64'h0);
        SPEED = new(bus, base + 64'h4);
        STATUS = new(bus, base + 64'h8);
        DATA = new(bus, base + 64'hc);
      endfunction
    endclass
  typedef class uart_c;
  typedef class pss_top;
  class uart_c extends zsp_component;
    uart_regs_c regs;
    pss_reg_bus_adapter reg_bus;

    function new(input string name, input zsp_component parent);
      super.new(name, parent);
      reg_bus = new();
      regs = new(reg_bus, 0);
    endfunction

    virtual task set_speed(input bit [15:0] divisor);
      regs.SPEED.write_val(divisor);
    endtask

    virtual task send(input bit [7:0] value);
      regs.DATA.write_val(value);
    endtask

    virtual task receive(output int ret);
      status_s status;
      bit [31:0] data;
      do begin
        regs.STATUS.read(status);
      end while ((status.received == 0));
      regs.DATA.read_val(data);
      ret = data[7:0];
      return;
    endtask
  endclass
  class pss_top extends zsp_component;
    uart_c uart;

    function new(input string name, input zsp_component parent);
      super.new(name, parent);
      uart = new("uart", this);
    endfunction
  endclass
  typedef class uart_c__set_speed_a;
  typedef class uart_c__one_a;
  typedef class uart_c__two_a;
  typedef class uart_c__conversation_a;
  class uart_c__set_speed_a extends zsp_action;
    uart_c comp;
    rand bit [15:0] divisor;

    constraint _c_0 {
      divisor inside {[1:4]};
    }

    virtual task body();
      comp.set_speed(divisor);
    endtask
  endclass
  class uart_c__one_a extends zsp_action;
    uart_c comp;
    rand bit [7:0] value;

    virtual task body();
      int data;
      comp.send(value);
      comp.receive(data);
      if ((data != value)) begin
        $error("received %x, expected %x", data, value);
      end
    endtask
  endclass
  class uart_c__two_a extends zsp_action;
    uart_c comp;
    rand bit [7:0] first;
    rand bit [7:0] second;

    virtual task body();
      int data;
      comp.send(first);
      comp.send(second);
      comp.receive(data);
      if ((data != first)) begin
        $error("received %x, expected %x", data, first);
      end
      comp.receive(data);
      if ((data != second)) begin
        $error("received %x, expected %x", data, second);
      end
    endtask
  endclass
  class uart_c__conversation_a extends zsp_action;
    uart_c comp;

    virtual task body();
      `ZSP_TRACE_ACTION("set_speed_a", comp.get_full_name());
      begin
        uart_c__set_speed_a _anon_uart_c__set_speed_a = new();
        _anon_uart_c__set_speed_a.comp = comp;
        _anon_uart_c__set_speed_a.pre_solve();
        if (!_anon_uart_c__set_speed_a.randomize())
          $fatal(1, "randomize failed: uart_c__set_speed_a");
        _anon_uart_c__set_speed_a.post_solve();
        _anon_uart_c__set_speed_a.body();
      end
      repeat (8) begin
          `ZSP_TRACE("select enter");
          begin : _zsp_sel
            int _pick = $urandom_range(0, 1);
            int _idx;
            _idx = ((_pick < 1) ? 0 : 1);
            case (_idx)
              0: begin
                `ZSP_TRACE_ACTION("one_a", comp.get_full_name());
                begin
                  uart_c__one_a _anon_uart_c__one_a = new();
                  _anon_uart_c__one_a.comp = comp;
                  _anon_uart_c__one_a.pre_solve();
                  if (!_anon_uart_c__one_a.randomize())
                    $fatal(1, "randomize failed: uart_c__one_a");
                  _anon_uart_c__one_a.post_solve();
                  _anon_uart_c__one_a.body();
                end
              end
              1: begin
                `ZSP_TRACE_ACTION("two_a", comp.get_full_name());
                begin
                  uart_c__two_a _anon_uart_c__two_a = new();
                  _anon_uart_c__two_a.comp = comp;
                  _anon_uart_c__two_a.pre_solve();
                  if (!_anon_uart_c__two_a.randomize())
                    $fatal(1, "randomize failed: uart_c__two_a");
                  _anon_uart_c__two_a.post_solve();
                  _anon_uart_c__two_a.body();
                end
              end
            endcase
          end
          `ZSP_TRACE("select exit");
      end
    endtask
  endclass

endpackage : zsp_gen_pkg
