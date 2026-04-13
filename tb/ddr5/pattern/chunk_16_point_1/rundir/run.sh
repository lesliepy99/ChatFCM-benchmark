vcs -sverilog -full64 \
    chk_non_mrr_transactions_disallowed_in_rptm.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
