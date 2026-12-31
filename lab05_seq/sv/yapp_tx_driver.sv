/*-----------------------------------------------------------------
File name     : yapp_tx_driver.sv
Description   : lab03_uvc YAPP TX driver
-------------------------------------------------------------------*/
class yapp_tx_driver extends uvm_driver #(yapp_packet);

  // רישום ב-Factory
  `uvm_component_utils(yapp_tx_driver)

  // בנאי
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // פונקציית שליחה (כרגע רק מדפיסה וממתינה 10ns לדיבאג)
  task send_to_dut(yapp_packet packet);
    `uvm_info("DRV", $sformatf("Packet is \n%s", packet.sprint()), UVM_LOW)
    #10ns;
  endtask : send_to_dut

  // לולאת הריצה הראשית של הדרייבר
  task run_phase(uvm_phase phase);
    forever begin
      seq_item_port.get_next_item(req); // מבקש חבילה מה-Sequencer
      send_to_dut(req);                 // שולח / מדפיס
      seq_item_port.item_done();        // מודיע לסיקוונסר שהחבילה הושלמה
    end
  endtask : run_phase

endclass : yapp_tx_driver