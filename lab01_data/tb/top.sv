
module top;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import yapp_pkg::*;

  // מגדירים שני מצביעים לחבילות כדי לבדוק שכפול והשוואה
  yapp_packet pkt;
  yapp_packet pkt_clone;

  initial begin
    pkt = new("pkt");

    `uvm_info("TOP", "=== 1. מגרילים ומדפיסים כרגיל בטבלה ===", UVM_LOW)
    if (pkt.randomize()) begin
      pkt.print(); // הדפסת טבלה רגילה
    end

    `uvm_info("TOP", "=== 2. הדפסה בתצורת עץ (Tree Printer) ===", UVM_LOW)
    // שינוי ה-printer הדיפולטיבי של UVM למדפסת עץ
    uvm_default_printer = uvm_default_tree_printer;
    pkt.print(); 

    // החזרת המדפסת לטבלה להמשך
    uvm_default_printer = uvm_default_table_printer;

    `uvm_info("TOP", "=== 3. בדיקת clone() והשוואת compare() ===", UVM_LOW)
    // יצירת עותק מדויק ועצמאי של החבילה בזיכרון (Deep Copy)
    $cast(pkt_clone, pkt.clone());

    // השוואה אוטומטית בין שתי החבילות
    if (pkt.compare(pkt_clone)) begin
      `uvm_info("TOP", "MATCH: החבילות זהות לחלוטין!", UVM_LOW)
    end else begin
      `uvm_error("TOP", "MISMATCH: נמצא חוסר התאמה!")
    end

    `uvm_info("TOP", "=== 4. שינוי שדה בחבילה המשוכפלת ובדיקת compare() שנכשל ===", UVM_LOW)
    pkt_clone.addr = (pkt.addr == 0) ? 2'h1 : 2'h0; // שינוי מכוון של הכתובת

    if (pkt.compare(pkt_clone)) begin
      `uvm_info("TOP", "MATCH!", UVM_LOW)
    end else begin
      `uvm_info("TOP", "EXPECTED MISMATCH: UVM זיהה מיד שהכתובות שונות!", UVM_LOW)
    end

  end
endmodule : top