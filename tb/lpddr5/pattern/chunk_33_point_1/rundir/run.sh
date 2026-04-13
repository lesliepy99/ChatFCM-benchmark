vcs -sverilog -full64 \
    chk_read_link_ecc_dbi_rd_mutual_exclusion.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
