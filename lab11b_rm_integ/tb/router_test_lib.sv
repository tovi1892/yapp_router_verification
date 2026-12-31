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

// =============================================================================
// CLASS: reg_access_test (Lab 11C Access Verification)
// =============================================================================
class reg_access_test extends base_test;

  `uvm_component_utils(reg_access_test)

  // 1. הגדרת Handle נוח לבלוק הרגיסטרים
  yapp_regs_c router_yapp_regs;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    uvm_reg::include_coverage("*", UVM_NO_COVERAGE);
    super.build_phase(phase);
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // 2. שיוך ה-Handle לפי הטופולוגיה: tb -> yapp_rm -> router_yapp_regs
    router_yapp_regs = tb.yapp_rm.router_yapp_regs;
  endfunction : connect_phase

  virtual task run_phase(uvm_phase phase);
    clk10_rst5_seq  clk_seq;
    uvm_status_e    status;
    uvm_reg_data_t  rdata;

    phase.raise_objection(this, "Starting reg_access_test");

    // א. יצירת שעון וביצוע איפוס לחומרה
    clk_seq = clk10_rst5_seq::type_id::create("clk_seq");
    clk_seq.start(tb.clock_and_reset.agent.sequencer);

    `uvm_info("REG_ACCESS", "==================================================", UVM_NONE)
    `uvm_info("REG_ACCESS", "  Lab 11C: Starting RW Register Access Verification", UVM_NONE)
    `uvm_info("REG_ACCESS", "==================================================", UVM_NONE)

    // -------------------------------------------------------------
    // סעיף 3.a: בדיקת רגיסטר RW (ctrl_reg)
    // -------------------------------------------------------------
    // שלב 1: Front-door write של ערך ייחודי (8'h01)
    `uvm_info("REG_ACCESS", "3.a.1: Front-door writing 8'h01 to ctrl_reg...", UVM_NONE)
    router_yapp_regs.ctrl_reg.write(status, 8'h01);
    if (status != UVM_IS_OK)
      `uvm_error("REG_ACCESS", "Front-door write to ctrl_reg failed!")

    // שלב 2: Backdoor Peek ישירות מה-DUT והשוואה לערך שנכתב
    router_yapp_regs.ctrl_reg.peek(status, rdata);
    `uvm_info("REG_ACCESS", $sformatf("3.a.2: Backdoor Peek returned: 0x%02x (Expected: 0x01)", rdata), UVM_NONE)
    if (rdata !== 8'h01)
      `uvm_error("REG_ACCESS", $sformatf("Peek MISMATCH! Got 0x%02x, expected 0x01", rdata))
    else
      `uvm_info("REG_ACCESS", "   --> SUCCESS: Peek matched written front-door value!", UVM_NONE)

    // שלב 3: Backdoor Poke של ערך חדש ישירות ל-DUT (8'h02)
    `uvm_info("REG_ACCESS", "3.a.3: Backdoor Poking 8'h02 into ctrl_reg flops...", UVM_NONE)
    router_yapp_regs.ctrl_reg.poke(status, 8'h02);

    // שלב 4: Front-door read דרך הבאס ובדיקת התאמה לערך שהוזרק
    router_yapp_regs.ctrl_reg.read(status, rdata);
    `uvm_info("REG_ACCESS", $sformatf("3.a.4: Front-door Read returned: 0x%02x (Expected: 0x02)", rdata), UVM_NONE)
    if (rdata !== 8'h02)
      `uvm_error("REG_ACCESS", $sformatf("Front-door read MISMATCH! Got 0x%02x, expected 0x02", rdata))
    else
      `uvm_info("REG_ACCESS", "   --> SUCCESS: Front-door read matched poked value!", UVM_NONE)

    `uvm_info("REG_ACCESS", "==================================================", UVM_NONE)
    `uvm_info("REG_ACCESS", "  Lab 11C: Starting RO Register Access Verification", UVM_NONE)
    `uvm_info("REG_ACCESS", "==================================================", UVM_NONE)

    // -------------------------------------------------------------
    // סעיף 3.b: בדיקת רגיסטר RO (addr0_cnt_reg)
    // -------------------------------------------------------------
    // שלב 1: Backdoor Poke של ערך ייחודי (8'h44)
    `uvm_info("REG_ACCESS", "3.b.1: Backdoor Poking 8'h44 into RO register addr0_cnt_reg...", UVM_NONE)
    router_yapp_regs.addr0_cnt_reg.poke(status, 8'h44);

    // שלב 2: Front-door read ובדיקת קריאת הערך המוזרק דרך הבאס
    router_yapp_regs.addr0_cnt_reg.read(status, rdata);
    `uvm_info("REG_ACCESS", $sformatf("3.b.2: Front-door Read returned: 0x%02x (Expected: 0x44)", rdata), UVM_NONE)
    if (rdata !== 8'h44)
      `uvm_error("REG_ACCESS", $sformatf("RO Front-door read MISMATCH! Got 0x%02x, expected 0x44", rdata))
    else
      `uvm_info("REG_ACCESS", "   --> SUCCESS: Front-door read matched poked RO value!", UVM_NONE)

    // שלב 3: Front-door write של ערך חדש (החומרה של ה-DUT אמורה להתעלם ממנו כי זה RO)
    `uvm_info("REG_ACCESS", "3.b.3: Attempting Front-door Write 8'hFF to RO register (DUT should ignore)...", UVM_NONE)
    router_yapp_regs.addr0_cnt_reg.write(status, 8'hFF);

    // שלב 4: Backdoor Peek לוודא שהערך ב-DUT אכן לא שונה על ידי הכתיבה
    router_yapp_regs.addr0_cnt_reg.peek(status, rdata);
    `uvm_info("REG_ACCESS", $sformatf("3.b.4: Backdoor Peek returned: 0x%02x (Expected UNCHANGED: 0x44)", rdata), UVM_NONE)
    if (rdata !== 8'h44)
      `uvm_error("REG_ACCESS", $sformatf("SECURITY BUG: RO register was overwritten! Got 0x%02x instead of 0x44", rdata))
    else
      `uvm_info("REG_ACCESS", "   --> SUCCESS: RO Register protected! Value stayed 0x44 despite write attempt.", UVM_NONE)

    #100;
    phase.drop_objection(this, "Completed reg_access_test successfully");
  endtask : run_phase

endclass : reg_access_test

// =============================================================================
// CLASS: reg_function_test (Lab 11C Functional Verification)
// =============================================================================
class reg_function_test extends uvm_test;
  `uvm_component_utils(reg_function_test)

  router_tb         tb;
  yapp_regs_c       yapp_rm;
  yapp_tx_sequencer yseqr;
  yapp_012_seq      yseq;

  function new(string name = "reg_function_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // 1. Clock and Reset Sequence
    uvm_config_wrapper::set(this, "tb.clock_and_reset.agent.sequencer.run_phase", 
                            "default_sequence", clk10_rst5_seq::type_id::get());
    // 2. Channel responders
    uvm_config_wrapper::set(this, "tb.chan*.rx_agent.sequencer.run_phase", 
                            "default_sequence", channel_rx_resp_seq::type_id::get());
    
    tb = router_tb::type_id::create("tb", this);
    yseq = yapp_012_seq::type_id::create("yseq");
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    yapp_rm = tb.yapp_rm.router_yapp_regs;
    yseqr   = tb.yapp.agent.sequencer;
  endfunction

  task run_phase(uvm_phase phase);
    uvm_status_e status;
    uvm_reg_data_t rdata;

    phase.raise_objection(this);

    `uvm_info("REG_FUNC", "==================================================", UVM_NONE)
    `uvm_info("REG_FUNC", "  Lab 11C: Starting Functional Register Verification (Step 5.d)", UVM_NONE)
    `uvm_info("REG_FUNC", "==================================================", UVM_NONE)

    #3000;

    // 1. Set only router enable bit in en_reg (8'h01)
    `uvm_info("REG_FUNC", "1. Setting ONLY router enable bit in en_reg (write 8'h01)...", UVM_NONE)
    yapp_rm.en_reg.write(status, 8'h01);

    // 2. Read en_reg to check value
    yapp_rm.en_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("2. Read en_reg = 0x%02h (Expected: 0x01)", rdata), UVM_NONE)
    if (rdata !== 8'h01)
      `uvm_error("REG_FUNC", $sformatf("en_reg MISMATCH! Got 0x%02h, expected 0x01", rdata))

    // 3. Execute yapp_012_seq instance
    `uvm_info("REG_FUNC", "3. Executing yapp_012_seq with counters DISABLED...", UVM_NONE)
    yseq.start(yseqr);
    #1000;

    // 4. Read all four address counter registers and check NOT incremented (remain 0)
    `uvm_info("REG_FUNC", "4. Checking addr0-3 counters (Expected: 0 because counters are disabled)...", UVM_NONE)
    yapp_rm.addr0_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr0_cnt_reg = %0d", rdata), UVM_NONE)
    if (rdata !== 8'd0) `uvm_error("REG_FUNC", $sformatf("addr0_cnt_reg should be 0, got %0d", rdata))

    yapp_rm.addr1_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr1_cnt_reg = %0d", rdata), UVM_NONE)
    if (rdata !== 8'd0) `uvm_error("REG_FUNC", $sformatf("addr1_cnt_reg should be 0, got %0d", rdata))

    yapp_rm.addr2_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr2_cnt_reg = %0d", rdata), UVM_NONE)
    if (rdata !== 8'd0) `uvm_error("REG_FUNC", $sformatf("addr2_cnt_reg should be 0, got %0d", rdata))

    yapp_rm.addr3_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr3_cnt_reg = %0d", rdata), UVM_NONE)
    if (rdata !== 8'd0) `uvm_error("REG_FUNC", $sformatf("addr3_cnt_reg should be 0, got %0d", rdata))

    // 5. Set ALL enable bits by writing en_reg (8'hFF)
    `uvm_info("REG_FUNC", "5. Setting ALL enable bits in en_reg (write 8'hFF)...", UVM_NONE)
    yapp_rm.en_reg.write(status, 8'hff);

    // 6. Execute yapp_012_seq TWICE
    `uvm_info("REG_FUNC", "6. Executing yapp_012_seq TWICE with all counters ENABLED...", UVM_NONE)
    yseq.start(yseqr);
    #1000;
    yseq.start(yseqr);
    #1000;

    // 7. Read all four address counters (Expected: addr0=2, addr1=2, addr2=2, addr3=0)
    `uvm_info("REG_FUNC", "7. Checking addr0-3 counters (Expected: 1, 2, 2, 0)...", UVM_NONE)
    yapp_rm.addr0_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr0_cnt_reg = %0d (Expected: 1)", rdata), UVM_NONE)
    if (rdata !== 8'd2) `uvm_error("REG_FUNC", $sformatf("addr0_cnt_reg MISMATCH! Got %0d, expected 2", rdata))

    yapp_rm.addr1_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr1_cnt_reg = %0d (Expected: 1)", rdata), UVM_NONE)
    if (rdata !== 8'd2) `uvm_error("REG_FUNC", $sformatf("addr1_cnt_reg MISMATCH! Got %0d, expected 2", rdata))

    yapp_rm.addr2_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr2_cnt_reg = %0d (Expected: 1)", rdata), UVM_NONE)
    if (rdata !== 8'd2) `uvm_error("REG_FUNC", $sformatf("addr2_cnt_reg MISMATCH! Got %0d, expected 2", rdata))

    yapp_rm.addr3_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   addr3_cnt_reg = %0d (Expected: 0)", rdata), UVM_NONE)
    if (rdata !== 8'd0) `uvm_error("REG_FUNC", $sformatf("addr3_cnt_reg MISMATCH! Got %0d, expected 0", rdata))

    // 8. Check parity error counter (Expected: 1) and oversized packet counter (Expected: 0)
    `uvm_info("REG_FUNC", "8. Checking error counters...", UVM_NONE)
    yapp_rm.parity_err_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   parity_err_cnt_reg = %0d (Expected: 1)", rdata), UVM_NONE)
    if (rdata !== 8'd1) `uvm_error("REG_FUNC", $sformatf("parity_err_cnt_reg MISMATCH! Got %0d, expected 2", rdata))

    yapp_rm.oversized_pkt_cnt_reg.read(status, rdata);
    `uvm_info("REG_FUNC", $sformatf("   oversized_pkt_cnt_reg = %0d (Expected: 0)", rdata), UVM_NONE)
    if (rdata !== 8'd0) `uvm_error("REG_FUNC", $sformatf("oversized_pkt_cnt_reg MISMATCH! Got %0d, expected 0", rdata))

    #1000;
    phase.drop_objection(this);
  endtask
endclass
