/*-----------------------------------------------------------------
File name     : router_mcsequencer.sv
Description   : Multichannel Sequencer for YAPP Router
-----------------------------------------------------------------*/
class router_mcsequencer extends uvm_sequencer;

  // 2.a. Component macro
  `uvm_component_utils(router_mcsequencer)

  // 2.b. References for HBUS and YAPP sequencers
  hbus_master_sequencer hbus_seqr;
  yapp_tx_sequencer     yapp_seqr;

  // Constructor
  function new(string name = "router_mcsequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

endclass : router_mcsequencer