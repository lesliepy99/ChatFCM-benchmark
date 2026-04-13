vcs -sverilog -full64 \
    chk_dmi_output_behavior_mode_restriction.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
