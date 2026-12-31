/*-----------------------------------------------------------------
File name     : router_module_env.sv
Description   : Router Module Environment (Reference + Scoreboard)
-----------------------------------------------------------------*/
class router_module_env extends uvm_env;
  `uvm_component_utils(router_module_env)

  // 1. שני הרכיבים הפנימיים
  router_reference  reference;
  router_scoreboard scoreboard;

  function new(string name = "router_module_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    reference  = router_reference::type_id::create("reference", this);
    scoreboard = router_scoreboard::type_id::create("scoreboard", this);
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    // חיבור פנימי: מוצא ה-Reference Model (חבילות חוקיות בלבד) מתחבר לכניסת ה-Scoreboard!
    reference.valid_yapp_out.connect(scoreboard.sb_yapp_in);
  endfunction : connect_phase

endclass : router_module_env
