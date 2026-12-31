/*-----------------------------------------------------------------
File name     : yapp_tx_agent.sv
Description   : lab03_uvc YAPP TX agent
-------------------------------------------------------------------*/
class yapp_tx_agent extends uvm_agent;

  // מצביעים לרכיבי ה-UVC
  yapp_tx_monitor   monitor;
  yapp_tx_driver    driver;
  yapp_tx_sequencer sequencer;

  // רישום ב-Factory עם שדה is_active (הקובע אם ה-Agent פעיל או פסיבי)
  `uvm_component_utils_begin(yapp_tx_agent)
    `uvm_field_enum(uvm_active_passive_enum, is_active, UVM_ALL_ON)
  `uvm_component_utils_end

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  // שלב הבנייה (Build Phase)
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // מוניטור נבנה תמיד!
    monitor = yapp_tx_monitor::type_id::create("monitor", this);

    if (is_active == UVM_ACTIVE) begin
      driver    = yapp_tx_driver::type_id::create("driver", this);
      sequencer = yapp_tx_sequencer::type_id::create("sequencer", this);
    end
   endfunction : build_phase

  // שלב החיבורים (Connect Phase): חיבור הדרייבר לסיקוונסר
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (is_active == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction : connect_phase

endclass : yapp_tx_agent