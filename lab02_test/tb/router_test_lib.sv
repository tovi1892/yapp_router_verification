/*-----------------------------------------------------------------
File name     : router_test_lib.sv
Description   : lab02_test test library
-------------------------------------------------------------------*/
class base_test extends uvm_test;

  // 1. רישום ב-Factory
  `uvm_component_utils(base_test)

  // 2. ידית (Handle) ל-Environment שיצרנו בשלב 2
  router_tb tb;

  // 3. בנאי לרכיב
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // 4. שלב ה-build_phase (יצירת ה-tb)
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("BUILD", "Executing build_phase of base_test", UVM_HIGH)
    
    // יצירת מופע של ה-testbench
    tb = new("tb", this);
  endfunction : build_phase

  // 5. שלב הדפסת ההיררכיה בסיום ההרכבה (End of Elaboration)
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology(); // מדפיס את עץ רכיבי ה-UVM שנבנה!
  endfunction : end_of_elaboration_phase

endclass : base_test