vcs -sverilog -full64 \
    chk_allowed_commands_in_continuous_burst_mode.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
