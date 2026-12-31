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

    uvm_config_int::set(this, "*", "recording_detail", 1);

    // נשים את השורה הזו בהערה כדי שלא תדרוס טסטים אחרים:
    // uvm_config_wrapper::set(this, "tb.yapp.agent.sequencer.run_phase",
    //                         "default_sequence",
    //                         yapp_5_packets::get_type());

    tb = router_tb::type_id::create("tb", this);
  endfunction : build_phase

  function void check_phase(uvm_phase phase);
  super.check_phase(phase);
  check_config_usage();
  endfunction : check_phase

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction : end_of_elaboration_phase

  task run_phase(uvm_phase phase);
    uvm_objection obj = phase.get_objection();
    obj.set_drain_time(this, 200ns);
  endtask : run_phase

endclass : base_test

class short_packet_test extends base_test;

  `uvm_component_utils(short_packet_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    // פקודת ה-Factory Override: החלף כל yapp_packet ב-short_yapp_packet
    set_type_override_by_type(yapp_packet::get_type(), short_yapp_packet::get_type());
    super.build_phase(phase);
  endfunction : build_phase

endclass : short_packet_test

// טסט קונפיגורציה    
class set_config_test extends base_test;

  `uvm_component_utils(set_config_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    // קובע את ה-agent למצב פסיבי לפני ש-tb נבנה!
    uvm_config_int::set(this, "tb.yapp.agent", "is_active", UVM_PASSIVE);
    super.build_phase(phase);
  endfunction : build_phase

endclass : set_config_test

class incr_payload_test extends base_test;
  `uvm_component_utils(incr_payload_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase); // קודם בונים את הבסיס

    // הגדרת הסיקוונס עם המטען העולה:
    uvm_config_wrapper::set(this, "tb.yapp.agent.sequencer.run_phase",
                            "default_sequence",
                            yapp_incr_payload_seq::get_type());

    // שימוש בחבילה קצרה
    set_type_override_by_type(yapp_packet::get_type(), short_yapp_packet::get_type());
  endfunction : build_phase
endclass : incr_payload_test

class exhaustive_seq_test extends base_test;
  `uvm_component_utils(exhaustive_seq_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // הגדרת הסיקוונס הכולל:
    uvm_config_wrapper::set(this, "tb.yapp.agent.sequencer.run_phase",
                            "default_sequence",
                            yapp_exhaustive_seq::get_type());

    // שימוש בחבילה קצרה:
    set_type_override_by_type(yapp_packet::get_type(), short_yapp_packet::get_type());
  endfunction : build_phase
endclass : exhaustive_seq_test

class yapp_012_test extends base_test;
  `uvm_component_utils(yapp_012_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_config_wrapper::set(this, "tb.yapp.agent.sequencer.run_phase",
                            "default_sequence",
                            yapp_012_seq::get_type());
  endfunction : build_phase
endclass : yapp_012_test

// -------------------------------------------------------------
// טסט מערכתי ראשי למעבדה 7 (סעיף 10 בחוברת)
// -------------------------------------------------------------
class simple_test extends base_test;

  `uvm_component_utils(simple_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    // א. הגדרת שימוש בחבילה קצרה
    set_type_override_by_type(yapp_packet::get_type(), short_yapp_packet::get_type());

    // ב. הגדרת סיקוונס הכניסה של ה-YAPP: שולח חבילות לכתובות 0, 1, 2
    uvm_config_wrapper::set(this, "tb.yapp.agent.sequencer.run_phase",
                            "default_sequence",
                            yapp_012_seq::get_type());

    // ג. הגדרת סיקוונס תגובה לשלושת ערוצי הפלט בפקודה אחת עם כוכבית (Wildcard!):
    uvm_config_wrapper::set(this, "tb.chan*.rx_agent.sequencer.run_phase",
                            "default_sequence",
                            channel_rx_resp_seq::get_type());

    // ד. הגדרת סיקוונס השעון והאיפוס (10 מחזורי שעון, 5 מחזורי איפוס):
    uvm_config_wrapper::set(this, "tb.clock_and_reset.agent.sequencer.run_phase",
                            "default_sequence",
                            clk10_rst5_seq::get_type());

    super.build_phase(phase);
  endfunction : build_phase

endclass : simple_test

class simple_mcseq_test extends base_test;
  `uvm_component_utils(simple_mcseq_test)

  function new(string name = "simple_mcseq_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    // 5.a. Type override: החלפת חבילות רגילות בחבילות קצרות בלבד
    set_type_override_by_type(yapp_packet::get_type(), short_yapp_packet::get_type());

    // ודאי שכתוב chan* (ולא channel*)
    uvm_config_wrapper::set(this, "tb.chan*.rx_agent.sequencer.run_phase",
                            "default_sequence", channel_rx_resp_seq::type_id::get());


    // 5.c. Default sequence עבור ה-Clock and Reset
    uvm_config_wrapper::set(this, "tb.clock_and_reset.agent.sequencer.run_phase",
                            "default_sequence", clk10_rst5_seq::type_id::get());

    // 5.d. הגדרת ה-Multichannel Sequence כ-default sequence של mcseqr
    uvm_config_wrapper::set(this, "tb.mcseqr.run_phase",
                            "default_sequence", router_simple_mcseq::type_id::get());

    // 5.e. שים לב: לא מגדירים default sequence ל-YAPP ולא ל-HBUS! השליטה בלעדית מ-mcseqr

    super.build_phase(phase);
  endfunction : build_phase

endclass : simple_mcseq_test