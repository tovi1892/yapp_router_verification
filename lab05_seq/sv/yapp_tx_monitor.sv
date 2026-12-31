/*-----------------------------------------------------------------
File name     : yapp_tx_monitor.sv
Description   : lab03_uvc YAPP TX monitor
-------------------------------------------------------------------*/
class yapp_tx_monitor extends uvm_monitor;

  `uvm_component_utils(yapp_tx_monitor)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  task run_phase(uvm_phase phase);
    `uvm_info("MON", "Inside yapp_tx_monitor run_phase", UVM_LOW)
  endtask : run_phase

endclass : yapp_tx_monitor