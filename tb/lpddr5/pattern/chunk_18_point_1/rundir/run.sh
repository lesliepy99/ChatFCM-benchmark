vcs -sverilog -full64 \
    chk_write32_requires_bg_or_16b_mode.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
