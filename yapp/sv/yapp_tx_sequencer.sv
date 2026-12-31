/*-----------------------------------------------------------------
File name     : yapp_tx_sequencer.sv
Description   : lab03_uvc YAPP TX sequencer
-------------------------------------------------------------------*/
class yapp_tx_sequencer extends uvm_sequencer #(yapp_packet);

  `uvm_component_utils(yapp_tx_sequencer)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

endclass : yapp_tx_sequencer