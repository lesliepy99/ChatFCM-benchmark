vcs -sverilog -full64 \
    chk_read_postamble_settings.sv \
    ../tb.sv \
    -o simv

./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
