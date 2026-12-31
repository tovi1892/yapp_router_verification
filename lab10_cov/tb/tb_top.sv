module tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // ייבוא כל חבילות ה-UVCs של המערכת (סעיף 7.a):
  import yapp_pkg::*;
  import channel_pkg::*;
  import hbus_pkg::*;
  import clock_and_reset_pkg::*;

  `include "packet_compare.sv"
  `include "router_scoreboard.sv"
  `include "router_reference.sv"
  `include "router_module_env.sv"
  `include "router_coverage.sv"    
  `include "router_mcsequencer.sv"
  `include "router_mcseqs_lib.sv"
  `include "router_tb.sv"
  `include "router_test_lib.sv"

  initial begin
    // חיבור ה-Virtual Interfaces ל-Config DB 
    yapp_vif_config::set(null, "*", "vif", hw_top.in0);
    clock_and_reset_vif_config::set(null, "*", "vif", hw_top.clk_rst_if);
    hbus_vif_config::set(null, "*", "vif", hw_top.hbus_in);

    // חיבור לכל ערוץ פלט בנפרד:
    channel_vif_config::set(null, "*.chan0.*", "vif", hw_top.chan0_in);
    channel_vif_config::set(null, "*.chan1.*", "vif", hw_top.chan1_in);
    channel_vif_config::set(null, "*.chan2.*", "vif", hw_top.chan2_in);

    run_test();
  end

endmodule : tb_top