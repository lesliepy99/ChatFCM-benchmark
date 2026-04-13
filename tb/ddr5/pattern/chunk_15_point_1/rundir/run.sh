vcs -sverilog -full64 \
    chk_mrr_nt_odt_during_power_down_not_allowed.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
