-64
-uvm
-timescale 1ns/1ns

// include directories
-incdir ../sv
-incdir ../../router_rtl

// compile files
../../router_rtl/yapp_router.sv
../sv/yapp_pkg.sv
../sv/yapp_if.sv
clkgen.sv
hw_top.sv
tb_top.sv