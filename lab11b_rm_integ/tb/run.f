-64
-uvm
-timescale 1ns/1ns

-incdir ../sv

// include directories
-incdir ../../yapp/sv
-incdir ../../channel/sv
-incdir ../../hbus/sv
-incdir ../../clock_and_reset/sv
-incdir ../../router_rtl

// compile files
../../router_rtl/yapp_router.sv

// 1. Clock and Reset UVC
../../clock_and_reset/sv/clock_and_reset_pkg.sv
../../clock_and_reset/sv/clock_and_reset_if.sv

// 2. Channel UVC
../../channel/sv/channel_pkg.sv
../../channel/sv/channel_if.sv

// 3. HBUS UVC
../../hbus/sv/hbus_pkg.sv
../../hbus/sv/hbus_if.sv

// 4. YAPP UVC
../../yapp/sv/yapp_pkg.sv
../../yapp/sv/yapp_if.sv

// 5. Register Model Packages
cdns_uvmreg_utils_pkg.sv
yapp_router_regs_rdb.sv

clkgen.sv
hw_top.sv
tb_top.sv
