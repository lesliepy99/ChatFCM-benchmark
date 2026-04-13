vcs -sverilog -full64 \
    chk_srx_to_sre_requires_extra_refresh.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
