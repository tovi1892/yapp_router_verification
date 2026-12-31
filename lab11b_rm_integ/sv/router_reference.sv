/*-----------------------------------------------------------------
File name     : router_reference.sv
Description   : Router Reference Model for filtering valid packets
-----------------------------------------------------------------*/
// לא מגדירים שוב את _yapp כי הוא כבר הוגדר בסקורבורד!
`uvm_analysis_imp_decl(_hbus)

class router_reference extends uvm_component;
  `uvm_component_utils(router_reference)

  // 1. כניסות מ-YAPP ומ-HBUS
  uvm_analysis_imp_yapp #(yapp_packet, router_reference)       yapp_in;
  uvm_analysis_imp_hbus #(hbus_transaction, router_reference)  hbus_in;

  // 2. יציאה לכיוון הסקורבורד
  uvm_analysis_port #(yapp_packet) valid_yapp_out;

  // 3. רגיסטרים פנימיים
  bit [7:0] maxpktsize = 8'd63;
  bit       router_en  = 1'b1;

  // מוני חבילות שנזרקו
  int packets_in            = 0;
  int packets_forwarded     = 0;
  int dropped_disabled      = 0;
  int dropped_size          = 0;
  int dropped_addr          = 0;

  function new(string name = "router_reference", uvm_component parent = null);
    super.new(name, parent);
    yapp_in        = new("yapp_in", this);
    hbus_in        = new("hbus_in", this);
    valid_yapp_out = new("valid_yapp_out", this);
  endfunction : new

  // 4. עדכון רגיסטרים מקומיים לפי HBUS
  virtual function void write_hbus(hbus_transaction tr);
    if (tr.hwr_rd == HBUS_WRITE) begin
      case (tr.haddr)
        16'h1000: begin
          maxpktsize = tr.hdata;
          `uvm_info("REF_HBUS", $sformatf("Updated MAXPKTSIZE register to: %0d", maxpktsize), UVM_LOW)
        end
        16'h1001: begin
          router_en = tr.hdata[0];
          `uvm_info("REF_HBUS", $sformatf("Updated ROUTER_EN register to: %0d", router_en), UVM_LOW)
        end
      endcase
    end
  endfunction : write_hbus

  // 5. סינון חבילות מ-YAPP
  virtual function void write_yapp(yapp_packet pkt);
    packets_in++;

    if (!router_en) begin
      `uvm_info("REF_DROP", "Packet dropped: Router is DISABLED", UVM_LOW)
      dropped_disabled++;
      // return;
    end

    if (pkt.length > maxpktsize) begin
      `uvm_info("REF_DROP", $sformatf("Packet dropped: Length %0d exceeds MAXPKTSIZE %0d", pkt.length, maxpktsize), UVM_LOW)
      dropped_size++;
      return;
    end

    if (pkt.addr > 2) begin
      `uvm_info("REF_DROP", $sformatf("Packet dropped: Illegal Address %0d", pkt.addr), UVM_LOW)
      dropped_addr++;
      return;
    end

    packets_forwarded++;
    valid_yapp_out.write(pkt);
  endfunction : write_yapp

  // 6. דוח סיכום בסיום
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("ROUTER_REF", "==================================================", UVM_LOW)
    `uvm_info("ROUTER_REF", "         ROUTER REFERENCE MODEL REPORT            ", UVM_LOW)
    `uvm_info("ROUTER_REF", "==================================================", UVM_LOW)
    `uvm_info("ROUTER_REF", $sformatf(" Total Packets Received     : %0d", packets_in), UVM_LOW)
    `uvm_info("ROUTER_REF", $sformatf(" Valid Packets Forwarded    : %0d", packets_forwarded), UVM_LOW)
    `uvm_info("ROUTER_REF", $sformatf(" Dropped (Router Disabled)  : %0d", dropped_disabled), UVM_LOW)
    `uvm_info("ROUTER_REF", $sformatf(" Dropped (Size Exceeded)    : %0d", dropped_size), UVM_LOW)
    `uvm_info("ROUTER_REF", $sformatf(" Dropped (Illegal Address)  : %0d", dropped_addr), UVM_LOW)
    `uvm_info("ROUTER_REF", "==================================================", UVM_LOW)
  endfunction : report_phase

endclass : router_reference
