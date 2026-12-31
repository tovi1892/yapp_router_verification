                    /*-----------------------------------------------------------------
File name     : router_test_lib.sv
Description   : lab02_test test library
-------------------------------------------------------------------*/
class base_test extends uvm_test;

  `uvm_component_utils(base_test)

  router_tb tb;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("BUILD", "Executing build_phase of base_test", UVM_HIGH)

    // הגדרת הסיקוונס לסיקוונסר:
    uvm_config_wrapper::set(this, "tb.yapp.agent.sequencer.run_phase",
                            "default_sequence",
                            yapp_5_packets::get_type());

    tb = new("tb", this);
  endfunction : build_phase

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction : end_of_elaboration_phase

endclass : base_test