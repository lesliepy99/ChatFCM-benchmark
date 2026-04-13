vcs -sverilog -full64 \
    chk_dm_disabled_wr_partial_high.sv \
    ../tb.sv \
    -o simv

./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
