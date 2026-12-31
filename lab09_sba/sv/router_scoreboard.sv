/*-----------------------------------------------------------------
File name     : router_scoreboard.sv
Description   : Scoreboard for YAPP Router
-----------------------------------------------------------------*/
`include "packet_compare.sv"

// הגדרת סיומות נפרדות עבור 4 כניסות ה-TLM
`uvm_analysis_imp_decl(_yapp)
`uvm_analysis_imp_decl(_chan0)
`uvm_analysis_imp_decl(_chan1)
`uvm_analysis_imp_decl(_chan2)

class router_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(router_scoreboard)

  // 4 פורטים לקבלת מידע
  uvm_analysis_imp_yapp  #(yapp_packet, router_scoreboard)    sb_yapp_in;
  uvm_analysis_imp_chan0 #(channel_packet, router_scoreboard) sb_chan0_in;
  uvm_analysis_imp_chan1 #(channel_packet, router_scoreboard) sb_chan1_in;
  uvm_analysis_imp_chan2 #(channel_packet, router_scoreboard) sb_chan2_in;

  // תורים פנימיים
  yapp_packet q_chan0[$];
  yapp_packet q_chan1[$];
  yapp_packet q_chan2[$];

  // מוני סטטיסטיקה
  int packets_in     = 0;
  int packets_out_0  = 0;
  int packets_out_1  = 0;
  int packets_out_2  = 0;
  int match_count    = 0;
  int mismatch_count = 0;

  function new(string name = "router_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    sb_yapp_in  = new("sb_yapp_in", this);
    sb_chan0_in = new("sb_chan0_in", this);
    sb_chan1_in = new("sb_chan1_in", this);
    sb_chan2_in = new("sb_chan2_in", this);
  endfunction : new

  // 1. קליטת חבילה מ-YAPP והכנסתה לתור המתאים
  virtual function void write_yapp(yapp_packet pkt);
    yapp_packet clone_pkt;
    $cast(clone_pkt, pkt.clone());

    case (clone_pkt.addr)
      2'b00: q_chan0.push_back(clone_pkt);
      2'b01: q_chan1.push_back(clone_pkt);
      2'b10: q_chan2.push_back(clone_pkt);
      default: `uvm_warning("SB", $sformatf("Packet dropped - illegal address: %0d", clone_pkt.addr))
    endcase
    packets_in++;
  endfunction : write_yapp

  // 2. קליטה והשוואה בערוץ 0
  virtual function void write_chan0(channel_packet cp);
    packets_out_0++;
    if (q_chan0.size() == 0) begin
      `uvm_error("SB_EMPTY_QUEUE", "Received packet on Channel 0, but expected queue is EMPTY!")
      mismatch_count++;
    end else begin
      yapp_packet yp = q_chan0.pop_front();
      if (comp_equal(yp, cp)) begin
        `uvm_info("SB_MATCH", "Packet MATCHED successfully on Channel 0!", UVM_LOW)
        match_count++;
      end else begin
        `uvm_error("SB_MISMATCH", "Packet MISMATCH on Channel 0!")
        mismatch_count++;
      end
    end
  endfunction : write_chan0

  // 3. קליטה והשוואה בערוץ 1
  virtual function void write_chan1(channel_packet cp);
    packets_out_1++;
    if (q_chan1.size() == 0) begin
      `uvm_error("SB_EMPTY_QUEUE", "Received packet on Channel 1, but expected queue is EMPTY!")
      mismatch_count++;
    end else begin
      yapp_packet yp = q_chan1.pop_front();
      if (comp_equal(yp, cp)) begin
        `uvm_info("SB_MATCH", "Packet MATCHED successfully on Channel 1!", UVM_LOW)
        match_count++;
      end else begin
        `uvm_error("SB_MISMATCH", "Packet MISMATCH on Channel 1!")
        mismatch_count++;
      end
    end
  endfunction : write_chan1

  // 4. קליטה והשוואה בערוץ 2
  virtual function void write_chan2(channel_packet cp);
    packets_out_2++;
    if (q_chan2.size() == 0) begin
      `uvm_error("SB_EMPTY_QUEUE", "Received packet on Channel 2, but expected queue is EMPTY!")
      mismatch_count++;
    end else begin
      yapp_packet yp = q_chan2.pop_front();
      if (comp_equal(yp, cp)) begin
        `uvm_info("SB_MATCH", "Packet MATCHED successfully on Channel 2!", UVM_LOW)
        match_count++;
      end else begin
        `uvm_error("SB_MISMATCH", "Packet MISMATCH on Channel 2!")
        mismatch_count++;
      end
    end
  endfunction : write_chan2

  // 5. בדיקה שכל התורים התרוקנו בסיום
  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (q_chan0.size() > 0)
      `uvm_error("SB_UNMATCHED", $sformatf("Channel 0 queue not empty! %0d packets missing.", q_chan0.size()))
    if (q_chan1.size() > 0)
      `uvm_error("SB_UNMATCHED", $sformatf("Channel 1 queue not empty! %0d packets missing.", q_chan1.size()))
    if (q_chan2.size() > 0)
      `uvm_error("SB_UNMATCHED", $sformatf("Channel 2 queue not empty! %0d packets missing.", q_chan2.size()))
  endfunction : check_phase

  // 6. הדפסת דוח מסכם
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SCOREBOARD", "==================================================", UVM_LOW)
    `uvm_info("SCOREBOARD", "           ROUTER SCOREBOARD REPORT               ", UVM_LOW)
    `uvm_info("SCOREBOARD", "==================================================", UVM_LOW)
    `uvm_info("SCOREBOARD", $sformatf(" Total Packets In (YAPP)    : %0d", packets_in), UVM_LOW)
    `uvm_info("SCOREBOARD", $sformatf(" Packets Out Channel 0      : %0d", packets_out_0), UVM_LOW)
    `uvm_info("SCOREBOARD", $sformatf(" Packets Out Channel 1      : %0d", packets_out_1), UVM_LOW)
    `uvm_info("SCOREBOARD", $sformatf(" Packets Out Channel 2      : %0d", packets_out_2), UVM_LOW)
    `uvm_info("SCOREBOARD", $sformatf(" Total MATCHES              : %0d", match_count), UVM_LOW)
    `uvm_info("SCOREBOARD", $sformatf(" Total MISMATCHES           : %0d", mismatch_count), UVM_LOW)
    `uvm_info("SCOREBOARD", "==================================================", UVM_LOW)
  endfunction : report_phase

endclass : router_scoreboard
