module hw_top;

  // אותות שעון ואיפוס גלובליים
  wire clock;
  wire reset;
  wire run_clock;
  wire [31:0] clock_period;

  // 1. ממשק שעון ואיפוס (סעיף 6.a-b בחוברת):
  clock_and_reset_if clk_rst_if (
    .clock(clock),
    .reset(reset),
    .run_clock(run_clock),
    .clock_period(clock_period)
  );

  // מחולל השעון מחובר לממשק השעון:
  clkgen clkgen_inst (
    .clock(clock),
    .run_clock(run_clock),
    .clock_period(clock_period)
  );

  // 2. ממשקי הכניסה והערוצים (סעיף 6.c בחוברת):
  yapp_if    in0      (clock, reset);
  hbus_if    hbus_in  (clock, reset);
  channel_if chan0_in (clock, reset);
  channel_if chan1_in (clock, reset);
  channel_if chan2_in (clock, reset);

  // 3. חיבור ה-DUT לכל הממשקים (סעיף 6.e בחוברת):
  yapp_router dut (
    .clock        (clock),
    .reset        (reset),
    .error        (),

    // כניסת YAPP:
    .in_data      (in0.in_data),
    .in_data_vld  (in0.in_data_vld),
    .in_suspend   (in0.in_suspend),

    // שלושת ערוצי הפלט מחוברים לממשקי ה-Channel:
    .data_0       (chan0_in.data),
    .data_vld_0   (chan0_in.data_vld),
    .suspend_0    (chan0_in.suspend),

    .data_1       (chan1_in.data),
    .data_vld_1   (chan1_in.data_vld),
    .suspend_1    (chan1_in.suspend),

    .data_2       (chan2_in.data),
    .data_vld_2   (chan2_in.data_vld),
    .suspend_2    (chan2_in.suspend),

    // ממשק ה-HBUS (שימי לב: שימוש ב-wire net hdata_w):
    .haddr        (hbus_in.haddr),
    .hdata        (hbus_in.hdata_w),
    .hen          (hbus_in.hen),
    .hwr_rd       (hbus_in.hwr_rd)
  );

endmodule : hw_top