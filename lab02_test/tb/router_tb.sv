/*-----------------------------------------------------------------
File name     : router_tb.sv
Description   : lab02_test router testbench environment
-------------------------------------------------------------------*/
class router_tb extends uvm_env;

  // 1. רישום הרכיב ב-Factory של UVM
  `uvm_component_utils(router_tb)

  // 2. בנאי של רכיב UVM (חייב לקבל name ו-parent)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // 3. שלב ה-build_phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("BUILD", "Executing build_phase of router_tb", UVM_HIGH)
  endfunction : build_phase

endclass : router_tb