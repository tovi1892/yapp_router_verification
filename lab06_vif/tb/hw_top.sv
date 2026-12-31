/*-----------------------------------------------------------------
File name     : hw_top.sv
Developers    : Kathleen Meade, Brian Dickinson
Created       : 01/04/11
Description   : lab06_vif hardware top module for acceleration
              : Instantiates clock generator and YAPP interface only for testing - no DUT
Notes         : From the Cadence "SystemVerilog Accelerated Verification with UVM" training
-------------------------------------------------------------------
Copyright Cadence Design Systems (c)2015
-----------------------------------------------------------------*/

module hw_top;

  // Clock and reset signals
  logic [31:0]  clock_period;
  logic         run_clock;
  logic         clock;
  logic         reset;

  // YAPP Interface to the DUT
  yapp_if in0(clock, reset);

  // CLKGEN module generates clock
  clkgen clkgen (
    .clock(clock),
    .run_clock(1'b1),
    .clock_period(32'd10)
  );

  initial begin
    reset <= 1'b0;
    // in0.in_suspend <= 1'b0;
    @(negedge clock)
      #1 reset <= 1'b1;
    @(negedge clock)
      #1 reset <= 1'b0;
  end

  // מופע של נתב החומרה האמיתי (DUT)
  yapp_router dut (
    .clock        (clock),
    .reset        (reset),
    .error        (),

    // ממשק כניסה מחובר ל-in0 שלנו:
    .in_data      (in0.in_data),
    .in_data_vld  (in0.in_data_vld),
    .in_suspend   (in0.in_suspend),

    // שלושת ערוצי הפלט:
    .data_0       (),
    .data_vld_0   (),
    .suspend_0    (1'b0), // 1'b0 מאפשר לחבילות לצאת ללא השהייה

    .data_1       (),
    .data_vld_1   (),
    .suspend_1    (1'b0),

    .data_2       (),
    .data_vld_2   (),
    .suspend_2    (1'b0),

    // ממשק ה-HBUS (לא בשימוש במעבדה זו):
    .haddr        (16'h0),
    .hdata        (),
    .hen          (1'b0),
    .hwr_rd       (1'b0)
  );

endmodule
