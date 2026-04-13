vcs -sverilog -full64 \
    chk_burst_length_write_pattern_mode.sv \
    ../tb.sv \
    -o simv

./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
