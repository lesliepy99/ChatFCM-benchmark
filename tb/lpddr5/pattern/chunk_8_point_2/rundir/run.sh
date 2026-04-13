vcs -sverilog -full64 \
    chk_zq_reset_resets_mr4_op5.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
