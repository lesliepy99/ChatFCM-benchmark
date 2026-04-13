vcs -sverilog -full64 \
    chk_bank_address_usage_bg_mode.sv \
    chk_bank_group_address_usage_bg_mode.sv \
    ../tb.sv \
    -o simv

# 运行仿真
./simv -cm func -cm_dir ./coverage.vdb

urg -full64 -dir ./coverage.vdb -report ./cov_report
