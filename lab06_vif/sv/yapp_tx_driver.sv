/*-----------------------------------------------------------------
File name     : yapp_tx_driver.sv
Description   : lab06_vif YAPP TX driver
-------------------------------------------------------------------*/
class yapp_tx_driver extends uvm_driver #(yapp_packet);

  `uvm_component_utils(yapp_tx_driver)

  // 1. הגדרת ה-Virtual Interface
  virtual interface yapp_if vif;

  // מונה חבילות שנשלחו
  int num_sent;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // 2. קבלת ה-Interface מה-Configuration Database
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!yapp_vif_config::get(this, "", "vif", vif))
      `uvm_error("NOVIF", "vif not set in yapp_tx_driver")
  endfunction : connect_phase

  // 3. שלב ה-run_phase שמפעיל במקביל את איפוס האותות ואת השליחה
  task run_phase(uvm_phase phase);
    fork
      get_and_drive();
      reset_signals();
    join
  endtask : run_phase

  // 4. קבלת חבילה מהסיקוונסר ושליחתה ל-DUT
  task get_and_drive();
    @(posedge vif.reset);
    @(negedge vif.reset);
    `uvm_info(get_type_name(), "Reset dropped", UVM_MEDIUM)
    forever begin
      seq_item_port.get_next_item(req);

      `uvm_info(get_type_name(), $sformatf("Sending Packet :\n%s", req.sprint()), UVM_HIGH)
       
      fork
        begin
          // העתקת ה-payload ישירות לזיכרון ה-Interface
          foreach (req.payload[i])
            vif.payload_mem[i] = req.payload[i];
          
          // שליחת שאר הארגומנטים לפונקציה של ה-Interface
          vif.send_to_dut(req.length, req.addr, req.parity, req.packet_delay);
        end
        // הקלטת הטרנזקציה לצפייה ב-Waveform ב-GUI
        @(posedge vif.drvstart) void'(begin_tr(req, "Driver_YAPP_Packet"));
      join

      end_tr(req);
      num_sent++;
      seq_item_port.item_done();
    end
  endtask : get_and_drive

  // 5. איפוס האותות ב-Interface
  task reset_signals();
    forever 
      vif.yapp_reset();
  endtask : reset_signals

  // 6. הדפסת דוח מסכם בסיום
  function void report_phase(uvm_phase phase);
    `uvm_info(get_type_name(), $sformatf("Report: YAPP TX driver sent %0d packets", num_sent), UVM_LOW)
  endfunction : report_phase

endclass : yapp_tx_driver