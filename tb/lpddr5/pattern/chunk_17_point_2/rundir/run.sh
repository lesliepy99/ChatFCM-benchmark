vcs -sverilog -full64 \
    chk_commands_between_activate_1_and_activate_2.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
