/*-----------------------------------------------------------------
File name     : router_tb.sv
Description   : lab11b_rm_integ router testbench with UVM Register Model
-----------------------------------------------------------------*/
class router_tb extends uvm_env;

  `uvm_component_utils(router_tb)

  // רכיבי ה-UVC של המערכת
  yapp_env             yapp;
  channel_env          chan0;
  channel_env          chan1;
  channel_env          chan2;
  hbus_env             hbus;
  clock_and_reset_env  clock_and_reset;
  router_mcsequencer   mcseqr;
  router_module_env    router_mod;
  router_coverage      cov;

  // מודל הרגיסטרים ומתאם HBUS (לפי rm_integration.txt)
  typedef yapp_router_regs_vendor_Cadence_Design_Systems_library_Yapp_Registers_version_1_5 yapp_router_regs_t;
  yapp_router_regs_t   yapp_rm;
  hbus_reg_adapter     reg2hbus;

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
    router_mod = router_module_env::type_id::create("router_mod", this);
    cov = router_coverage::type_id::create("cov", this);

    // בניית מודל הרגיסטרים ונעילתו (לפי rm_integration.txt)
    yapp_rm = yapp_router_regs_t::type_id::create("yapp_rm", this);
    yapp_rm.build();
    yapp_rm.lock_model();
    yapp_rm.set_hdl_path_root("hw_top.dut");
    yapp_rm.default_map.set_auto_predict(1);

    // יצירת מתאם ה-HBUS
    reg2hbus = hbus_reg_adapter::type_id::create("reg2hbus", this);

  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase); 
    mcseqr.yapp_seqr = yapp.agent.sequencer;
    mcseqr.hbus_seqr = hbus.masters[0].sequencer;

    // חיבורים ל-Reference Model ולסקורבורד
    yapp.agent.monitor.item_collected_port.connect(router_mod.reference.yapp_in);
    hbus.bus_monitor.item_collected_port.connect(router_mod.reference.hbus_in);

    chan0.rx_agent.monitor.item_collected_port.connect(router_mod.scoreboard.sb_chan0_in);
    chan1.rx_agent.monitor.item_collected_port.connect(router_mod.scoreboard.sb_chan1_in);
    chan2.rx_agent.monitor.item_collected_port.connect(router_mod.scoreboard.sb_chan2_in);

    // חיבור ה-Coverage
    yapp.agent.monitor.item_collected_port.connect(cov.analysis_export);

    // חיבור ה-Register Model ל-HBUS Sequencer דרך המתאם!
    yapp_rm.default_map.set_sequencer(hbus.masters[0].sequencer, reg2hbus);

  endfunction : connect_phase

endclass : router_tb
