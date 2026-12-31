module tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import yapp_pkg::*;

  `include "router_tb.sv"
  `include "router_test_lib.sv"

  initial begin
    // חיבור ה-Interface של החומרה לכל רכיבי ה-UVM:
    yapp_vif_config::set(null, "*", "vif", hw_top.in0);

    run_test();
  end

endmodule : tb_top