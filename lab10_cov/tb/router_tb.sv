/*-----------------------------------------------------------------
File name     : router_tb.sv
Description   : lab07_integ router testbench environment
-------------------------------------------------------------------*/
class router_tb extends uvm_env;

  `uvm_component_utils(router_tb)

  // 1. הגדרת כל רכיבי ה-UVC של המערכת
  yapp_env             yapp;
  channel_env          chan0;
  channel_env          chan1;
  channel_env          chan2;
  hbus_env             hbus;
  clock_and_reset_env  clock_and_reset;
  router_mcsequencer mcseqr;
  // router_scoreboard sb;
  router_module_env router_mod;
  router_coverage cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("BUILD", "Executing build_phase of router_tb", UVM_HIGH)

    // בניית ה-YAPP UVC
    yapp = yapp_env::type_id::create("yapp", this);

    // קונפיגורציה ובנייה של 3 ערוצי הפלט:
    uvm_config_int::set(this, "chan0", "channel_id", 0);
    uvm_config_int::set(this, "chan1", "channel_id", 1);
    uvm_config_int::set(this, "chan2", "channel_id", 2);

    chan0 = channel_env::type_id::create("chan0", this);
    chan1 = channel_env::type_id::create("chan1", this);
    chan2 = channel_env::type_id::create("chan2", this);

    // קונפיגורציה ובנייה של ה-HBUS UVC:
    uvm_config_int::set(this, "hbus", "num_masters", 1);
    uvm_config_int::set(this, "hbus", "num_slaves", 0);
    hbus = hbus_env::type_id::create("hbus", this);

    // בניית ה-Clock and Reset UVC:
    clock_and_reset = clock_and_reset_env::type_id::create("clock_and_reset", this);
    mcseqr = router_mcsequencer::type_id::create("mcseqr", this);
    // sb = router_scoreboard::type_id::create("sb", this);
    router_mod = router_module_env::type_id::create("router_mod", this);
    cov = router_coverage::type_id::create("cov", this);

  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    
    super.connect_phase(phase); 
    mcseqr.yapp_seqr = yapp.agent.sequencer;
    mcseqr.hbus_seqr = hbus.masters[0].sequencer;
    // // חיבור כניסת YAPP
    // yapp.agent.monitor.item_collected_port.connect(sb.sb_yapp_in);

    // // חיבור שלושת ערוצי הפלט
    // chan0.rx_agent.monitor.item_collected_port.connect(sb.sb_chan0_in);
    // chan1.rx_agent.monitor.item_collected_port.connect(sb.sb_chan1_in);
    // chan2.rx_agent.monitor.item_collected_port.connect(sb.sb_chan2_in);
    // כניסות הנתב מתחברות ל-Reference Model (שיושב בתוך router_mod)
    yapp.agent.monitor.item_collected_port.connect(router_mod.reference.yapp_in);
    hbus.bus_monitor.item_collected_port.connect(router_mod.reference.hbus_in);
    // יציאות הערוצים מתחברות לסקורבורד (שיושב בתוך router_mod)
    chan0.rx_agent.monitor.item_collected_port.connect(router_mod.scoreboard.sb_chan0_in);
    chan1.rx_agent.monitor.item_collected_port.connect(router_mod.scoreboard.sb_chan1_in);
    chan2.rx_agent.monitor.item_collected_port.connect(router_mod.scoreboard.sb_chan2_in);

    // מחברים את המוניטור של ה-YAPP ישירות לכניסת ה-Coverage
    yapp.agent.monitor.item_collected_port.connect(cov.analysis_export);

  endfunction : connect_phase

endclass : router_tb