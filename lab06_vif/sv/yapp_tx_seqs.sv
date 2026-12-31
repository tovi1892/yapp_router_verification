/*-----------------------------------------------------------------
File name     : yapp_tx_seqs.sv
Developers    : Kathleen Meade, Brian Dickinson
Created       : 01/04/11
Description   : YAPP UVC simple TX test sequence for labs 2 to 4
Notes         : From the Cadence "SystemVerilog Advanced Verification with UVM" training
-------------------------------------------------------------------
Copyright Cadence Design Systems (c)2015
-----------------------------------------------------------------*/

//------------------------------------------------------------------------------
//
// SEQUENCE: base yapp sequence - base sequence with objections from which 
// all sequences can be derived
//
//------------------------------------------------------------------------------
class yapp_base_seq extends uvm_sequence #(yapp_packet);
  
  // Required macro for sequences automation
  `uvm_object_utils(yapp_base_seq)

  // Constructor
  function new(string name="yapp_base_seq");
    super.new(name);
  endfunction

  task pre_body();
    uvm_phase phase;
    `ifdef UVM_VERSION_1_2
      // in UVM1.2, get starting phase from method
      phase = get_starting_phase();
    `else
      phase = starting_phase;
    `endif
    if (phase != null) begin
      phase.raise_objection(this, get_type_name());
      `uvm_info(get_type_name(), "raise objection", UVM_MEDIUM)
    end
  endtask : pre_body

  task post_body();
    uvm_phase phase;
    `ifdef UVM_VERSION_1_2
      // in UVM1.2, get starting phase from method
      phase = get_starting_phase();
    `else
      phase = starting_phase;
    `endif
    if (phase != null) begin
      phase.drop_objection(this, get_type_name());
      `uvm_info(get_type_name(), "drop objection", UVM_MEDIUM)
    end
  endtask : post_body

endclass : yapp_base_seq

//------------------------------------------------------------------------------
//
// SEQUENCE: yapp_5_packets
//
//  Configuration setting for this sequence
//    - update <path> to be hierarchial path to sequencer 
//
//  uvm_config_wrapper::set(this, "<path>.run_phase",
//                                 "default_sequence",
//                                 yapp_5_packets::get_type());
//
//------------------------------------------------------------------------------
class yapp_5_packets extends yapp_base_seq;
  
  // Required macro for sequences automation
  `uvm_object_utils(yapp_5_packets)

  // Constructor
  function new(string name="yapp_5_packets");
    super.new(name);
  endfunction

  // Sequence body definition
  virtual task body();
    `uvm_info(get_type_name(), "Executing yapp_5_packets sequence", UVM_LOW)
     repeat(5)
      `uvm_do(req)
  endtask
  
endclass : yapp_5_packets

// -------------------------------------------------------------
// סעיף 3: חבילה בודדת לערוץ 1 בלבד (addr == 1)
// -------------------------------------------------------------
class yapp_1_seq extends yapp_base_seq;
  `uvm_object_utils(yapp_1_seq)

  function new(string name="yapp_1_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Executing yapp_1_seq", UVM_LOW)
    `uvm_do_with(req, {addr == 1;})
  endtask
endclass : yapp_1_seq


// -------------------------------------------------------------
// סעיף 4: שלוש חבילות עם כתובות עולות (0, 1, 2)
// -------------------------------------------------------------
class yapp_012_seq extends yapp_base_seq;
  `uvm_object_utils(yapp_012_seq)

  function new(string name="yapp_012_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Executing yapp_012_seq", UVM_LOW)
    `uvm_do_with(req, {addr == 0;})
    `uvm_do_with(req, {addr == 1;})
    `uvm_do_with(req, {addr == 2;})
  endtask
endclass : yapp_012_seq


// -------------------------------------------------------------
// סעיף 5: סיקוונס מקונן - מריץ את yapp_1_seq שלוש פעמים
// -------------------------------------------------------------
class yapp_111_seq extends yapp_base_seq;
  `uvm_object_utils(yapp_111_seq)

  yapp_1_seq seq1; // מופע של הסיקוונס הפנימי

  function new(string name="yapp_111_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Executing yapp_111_seq", UVM_LOW)
    repeat (3) begin
      `uvm_do(seq1)
    end
  endtask
endclass : yapp_111_seq


// -------------------------------------------------------------
// סעיף 6: שתי חבילות לאותה כתובת אקראית
// -------------------------------------------------------------
class yapp_repeat_addr_seq extends yapp_base_seq;
  `uvm_object_utils(yapp_repeat_addr_seq)

  rand bit [1:0] target_addr;
  constraint legal_addr { target_addr inside {[0:2]}; }

  function new(string name="yapp_repeat_addr_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Executing yapp_repeat_addr_seq", UVM_LOW)
    `uvm_do_with(req, {addr == target_addr;})
    `uvm_do_with(req, {addr == target_addr;})
  endtask
endclass : yapp_repeat_addr_seq


// -------------------------------------------------------------
// סעיף 7: חבילה עם נתוני Payload עולים (0, 1, 2...)
// שימוש ב-`uvm_create ו-`uvm_send
// -------------------------------------------------------------
class yapp_incr_payload_seq extends yapp_base_seq;
  `uvm_object_utils(yapp_incr_payload_seq)

  function new(string name="yapp_incr_payload_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Executing yapp_incr_payload_seq", UVM_LOW)
    
    `uvm_create(req)                         // 1. יצירת החבילה
    if (!req.randomize())                    // 2. הגרלת שדות (אורך, כתובת וכו')
      `uvm_error("RAND_FAIL", "Randomization failed!")

    foreach (req.payload[i]) begin           // 3. שינוי ידני של ה-payload לערכים עולים
      req.payload[i] = i;
    end

    req.set_parity();                        // 4. עדכון מחדש של ה-Parity לפי הנתונים החדשים!
    `uvm_send(req)                           // 5. שליחת החבילה לדרייבר
  endtask
endclass : yapp_incr_payload_seq

// סיקוונס כולל שמריץ את כל הבדיקות שיצרנו (סעיף 9 בחוברת)
class yapp_exhaustive_seq extends yapp_base_seq;
  `uvm_object_utils(yapp_exhaustive_seq)

  // מופעים של כל הסיקוונסים
  yapp_1_seq             seq_1;
  yapp_012_seq           seq_012;
  yapp_111_seq           seq_111;
  yapp_repeat_addr_seq   seq_repeat;
  yapp_incr_payload_seq  seq_incr;

  function new(string name="yapp_exhaustive_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Executing yapp_exhaustive_seq", UVM_LOW)
    `uvm_do(seq_1)
    `uvm_do(seq_012)
    `uvm_do(seq_111)
    `uvm_do(seq_repeat)
    `uvm_do(seq_incr)
  endtask
endclass : yapp_exhaustive_seq