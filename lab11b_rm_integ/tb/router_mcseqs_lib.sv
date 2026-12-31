/*-----------------------------------------------------------------
File name     : router_mcseqs_lib.sv
Description   : Multichannel Sequence Library for YAPP Router
-----------------------------------------------------------------*/
class router_simple_mcseq extends uvm_sequence;

  // 3.a. Object macro & Constructor
  `uvm_object_utils(router_simple_mcseq)

  function new(string name = "router_simple_mcseq");
    super.new(name);
  endfunction : new

  // 3.b. Declare p_sequencer to access sub-sequencers directly
  `uvm_declare_p_sequencer(router_mcsequencer)

  // ידיות (Handles) לסיקוונסים המדויקים מתוך ה-grep:
  hbus_small_packet_seq      hbus_small_pkt;
  hbus_read_max_pkt_seq      hbus_rd_max_pkt;
  hbus_set_default_regs_seq  hbus_large_pkt;  // מגדיר רגיסטרים ל-Default (גודל 63 = Large)
  yapp_012_seq               yapp_012;
  yapp_1_seq                 yapp_single;     // שולח חבילה אקראית

  // 3.c. The orchestrated body
  virtual task body();
    // הרמת Objection
    if (starting_phase != null)
      starting_phase.raise_objection(this);

    `uvm_info("MCSEQ", "1. Setting router for SMALL packets (<21) and ENABLE...", UVM_LOW)
    `uvm_do_on(hbus_small_pkt, p_sequencer.hbus_seqr)

    `uvm_info("MCSEQ", "2. Reading MAXPKTSIZE register to verify setting...", UVM_LOW)
    `uvm_do_on(hbus_rd_max_pkt, p_sequencer.hbus_seqr)

    `uvm_info("MCSEQ", "3. Sending 6 consecutive YAPP packets to 0, 1, 2...", UVM_LOW)
    repeat (2) begin
      `uvm_do_on(yapp_012, p_sequencer.yapp_seqr)
    end

    `uvm_info("MCSEQ", "4. Setting router for LARGE packets (<64)...", UVM_LOW)
    `uvm_do_on(hbus_large_pkt, p_sequencer.hbus_seqr)

    `uvm_info("MCSEQ", "5. Reading MAXPKTSIZE register to verify setting...", UVM_LOW)
    `uvm_do_on(hbus_rd_max_pkt, p_sequencer.hbus_seqr)

    `uvm_info("MCSEQ", "6. Sending random sequence of 6 YAPP packets...", UVM_LOW)
    repeat (6) begin
      `uvm_do_on(yapp_single, p_sequencer.yapp_seqr)
    end

    // הורדת Objection
    if (starting_phase != null)
      starting_phase.drop_objection(this);
  endtask : body

endclass : router_simple_mcseq