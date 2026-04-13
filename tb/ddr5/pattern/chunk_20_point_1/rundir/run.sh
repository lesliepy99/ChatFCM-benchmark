vcs -sverilog -full64 \
    chk_wr_partial_low_with_dm_n.sv \
    ../tb.sv \
    -o simv

./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
