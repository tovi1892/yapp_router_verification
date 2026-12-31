module tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // ייבוא כל חבילות ה-UVCs של המערכת:
  import yapp_pkg::*;
  import channel_pkg::*;
  import hbus_pkg::*;
  import clock_and_reset_pkg::*;
  import yapp_router_reg_pkg::*;

// Typedef עבור ה-Register Model שנוצר ע"י reg_verifier
typedef yapp_router_regs_vendor_Cadence_Design_Systems_library_Yapp_Registers_version_1_5 yapp_router_regs_t;

  // ייבוא חבילת מודל הרגיסטרים:
  import cdns_uvmreg_utils_pkg::*;
  import yapp_router_reg_pkg::*;

  `include "packet_compare.sv"
  `include "router_scoreboard.sv"
  `include "router_reference.sv"
  `include "router_module_env.sv"
  `include "router_coverage.sv"    
  `include "router_mcsequencer.sv"
  `include "router_mcseqs_lib.sv"
  `include "router_tb.sv"
  `include "router_test_lib.sv"
  `include "reset_test.sv"
  
  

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
