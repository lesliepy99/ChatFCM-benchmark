vcs -sverilog -full64 \
    chk_read_prohibited_during_mr26_op_0_1b.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
