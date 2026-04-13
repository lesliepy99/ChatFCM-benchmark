module chk_activate_same_bank_group_timing (
  input  logic clk,
  input  logic rst_n,
  input  logic [3:0] ACT,
  input  logic [2:0] BG,
  input  logic [1:0] BA,
  input  logic [3:0] current_cmd,
  input  logic [31:0] current_cycle
);

  // 使用 localparam 直接作为常量，供 covergroup 使用
  localparam int tRRD_S_VALUE = 8;
  localparam int tRRD_L_VALUE = 8;
  localparam int tRRDmin_VALUE = 6;
  localparam int tFAW_VALUE = 32;

  // is_ACT
  logic is_ACT;
  assign is_ACT = (current_cmd == ACT);

  // 寄存上一次 ACT 的状态、周期、BG 和 BA
  logic        prev_ACT_seen;
  logic [31:0] prev_ACT_cycle;
  logic [2:0]  prev_BG;
  logic [1:0]  prev_BA; // 新增：记录上一次的 Bank Address

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      prev_ACT_seen  <= 1'b0;
      prev_ACT_cycle <= '0;
      prev_BG        <= '0;
      prev_BA        <= '0;
    end
    else if (is_ACT) begin
      prev_ACT_seen  <= 1'b1;
      prev_ACT_cycle <= current_cycle;
      prev_BG        <= BG;
      prev_BA        <= BA; // 更新 prev_BA
    end
  end

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_ACT_cycle;

  // 判断是否为 同一个 Bank Group，但是 不同的 Bank
  logic same_BG_diff_BA;
  assign same_BG_diff_BA = (BG == prev_BG) && (BA != prev_BA);

  // sample: 当前是 ACT，且之前有过 ACT，且属于 Same BG + Diff BA
  logic sample;
  assign sample = is_ACT && prev_ACT_seen && same_BG_diff_BA;

  // Constraint: sample -> distance >= tRRD_L

  covergroup cg_activate_same_bank_group_timing @(posedge clk);
    option.per_instance = 1;

    cp_sample: coverpoint sample {
      bins fired = {1};
    }

    // 使用 localparam 常量 tRRD_L_VALUE
    cp_distance: coverpoint distance iff (sample) {
      illegal_bins below_bound = {[0 : tRRD_L_VALUE-1]};
      bins at_bound            = {tRRD_L_VALUE};
      bins near_above          = {[tRRD_L_VALUE+1 : tRRD_L_VALUE+4]};
      bins far_above           = {[tRRD_L_VALUE+5 : $]};
    }

    // 为 BG 和 BA 显式定义 coverpoint (可选，用于观察哪些 BG/BA 组合被覆盖到)
    cp_BG: coverpoint BG iff (sample);
    
    // Cross 覆盖：观察不同 Bank Group 下的 tRRD_L 命中情况
    cp_cross: cross cp_sample, cp_distance, cp_BG;

  endgroup

  cg_activate_same_bank_group_timing cg_inst = new();

endmodule