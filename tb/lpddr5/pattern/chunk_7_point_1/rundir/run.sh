vcs -sverilog -full64 \
    chk_zq_stop_enabled_in_background_calibration.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report