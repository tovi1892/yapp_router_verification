/*-----------------------------------------------------------------
File name     : top.sv
Description   : lab02_test top module
-------------------------------------------------------------------*/
module top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import yapp_pkg::*;

  // הכללת ה-Testbench וספריית הטסטים לפי הסדר
  `include "router_tb.sv"
  `include "router_test_lib.sv"

  initial begin
    // הפעלת מחזור החיים והשלבים (Phasing) של UVM
    run_test();
  end

endmodule : top