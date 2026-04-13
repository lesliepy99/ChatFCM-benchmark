vcs -sverilog -full64 \
    chk_cas_ws_fs_required_before_mrw.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
