vcs -sverilog -full64 \
    chk_masked_write_tccdmw_constraint_8b_16b.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
