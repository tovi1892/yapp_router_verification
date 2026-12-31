/*-----------------------------------------------------------------
File name     : router_tb.sv
Description   : lab03_uvc router testbench environment
-------------------------------------------------------------------*/
class router_tb extends uvm_env;

  `uvm_component_utils(router_tb)

  // ידית לרכיב ה-YAPP UVC
  yapp_env yapp;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("BUILD", "Executing build_phase of router_tb", UVM_HIGH)

    // בניית מופע ה-YAPP UVC
    yapp = yapp_env::type_id::create("yapp", this);
  endfunction : build_phase

endclass : router_tb