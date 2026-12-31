/*-----------------------------------------------------------------
File name     : yapp_tx_monitor.sv
Description   : lab06_vif YAPP TX monitor
-------------------------------------------------------------------*/
class yapp_tx_monitor extends uvm_monitor;

  `uvm_component_utils(yapp_tx_monitor)

  // 1. הגדרת ה-Virtual Interface
  virtual interface yapp_if vif;

  // Analysis Port לשליחת חבילות לסקורבורד
  uvm_analysis_port #(yapp_packet) item_collected_port;

  // משתנה חבילה ומונה חבילות שנקלטו
  yapp_packet pkt;
  int num_pkt_col;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    item_collected_port = new("item_collected_port", this);
  endfunction : new

  // 2. חיבור ה-Interface ב-connect_phase
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!yapp_vif_config::get(this, "", "vif", vif))
      `uvm_error("NOVIF", "vif not set in yapp_tx_monitor")
  endfunction : connect_phase

  // 3. איסוף החבילות מתוך ה-Interface והקלטת טרנזקציה ל-GUI
  task run_phase(uvm_phase phase);
    // המתנה לסיום ה-Reset
    @(posedge vif.reset);
    @(negedge vif.reset);
    `uvm_info(get_type_name(), "Detected Reset Done", UVM_MEDIUM)

    forever begin 
      pkt = yapp_packet::type_id::create("pkt", this);

      fork
        // דגימת החבילה מה-Interface
        vif.collect_packet(pkt.length, pkt.addr, pkt.payload, pkt.parity);
        
        // סימון תחילת הטרנזקציה לצפייה ב-Waveform
        @(posedge vif.monstart) void'(begin_tr(pkt, "Monitor_YAPP_Packet"));
      join

      // חישוב האם ה-Parity שנקלט תקין
      pkt.parity_type = (pkt.parity == pkt.calc_parity()) ? GOOD_PARITY : BAD_PARITY;
      
      // סיום הטרנזקציה
      end_tr(pkt);
      `uvm_info(get_type_name(), $sformatf("Packet Collected :\n%s", pkt.sprint()), UVM_LOW)
      num_pkt_col++;

      // שידור החבילה לסקורבורד
      item_collected_port.write(pkt);
    end
  endtask : run_phase

  // 4. הדפסת סיכום בסיום
  function void report_phase(uvm_phase phase);
    `uvm_info(get_type_name(), $sformatf("Report: YAPP Monitor Collected %0d Packets", num_pkt_col), UVM_LOW)
  endfunction : report_phase

endclass : yapp_tx_monitor
