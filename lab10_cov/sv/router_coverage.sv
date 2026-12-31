/*-----------------------------------------------------------------
File name     : router_coverage.sv
Description   : Functional Coverage Model for YAPP Router
-----------------------------------------------------------------*/
class router_coverage extends uvm_subscriber #(yapp_packet);
  `uvm_component_utils(router_coverage)

  // חבילה שנדגמת בכל רגע נתון
  yapp_packet pkt;

  // הגדרת קבוצת הכיסוי (Covergroup)
  covergroup yapp_cov_cg;
    option.per_instance = 1;

    // 1. כיסוי כתובות
    addr_cp: coverpoint pkt.addr {
      bins ch0       = {0};
      bins ch1       = {1};
      bins ch2       = {2};
      bins illegal_3 = {3};
    }

    // 2. כיסוי אורכים
    len_cp: coverpoint pkt.length {
      bins min_pkt    = {1};
      bins small_pkt  = {[2:10]};
      bins medium_pkt = {[11:20]};
      bins large_pkt  = {[21:62]};
      bins max_pkt    = {63};
    }

    // 3. כיסוי Parity - מפורש מתוך yapp_pkg למניעת כפילות!
    parity_cp: coverpoint pkt.parity_type {
      bins good_parity = {yapp_pkg::GOOD_PARITY};
      bins bad_parity  = {yapp_pkg::BAD_PARITY};
    }

    // 4. כיסוי מוצלב (Cross Coverage)
    addr_X_len: cross addr_cp, len_cp;
    addr_X_parity: cross addr_cp, parity_cp;

  endgroup : yapp_cov_cg

  // Constructor
  function new(string name = "router_coverage", uvm_component parent = null);
    super.new(name, parent);
    yapp_cov_cg = new();
  endfunction : new

  // פונקציית ה-write שנקראת אוטומטית בכל פעם שחבילה נדגמת
  virtual function void write(yapp_packet t);
    this.pkt = t;
    yapp_cov_cg.sample();
  endfunction : write

  // הדפסת אחוזי הכיסוי בסיום הסימולציה
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COVERAGE", "==================================================", UVM_LOW)
    `uvm_info("COVERAGE", $sformatf(" YAPP Router Functional Coverage: %0.2f%%", yapp_cov_cg.get_inst_coverage()), UVM_LOW)
    `uvm_info("COVERAGE", "==================================================", UVM_LOW)
  endfunction : report_phase

endclass : router_coverage
