module chk_activate_diff_bank_group_timing (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT,
  input logic [2:0] BG,
  input logic [1:0] BA,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // tRRD_S
  logic [31:0] tRRD_S;
  localparam logic [31:0] tRRD_S_VALUE = 32'd8;
  assign tRRD_S = tRRD_S_VALUE;

  // tRRD_L
  logic [31:0] tRRD_L;
  localparam logic [31:0] tRRD_L_VALUE = 32'd8;
  assign tRRD_L = tRRD_L_VALUE;

  // tRRDmin
  logic [2:0] tRRDmin;
  localparam logic [2:0] tRRDmin_VALUE = 3'b110;
  assign tRRDmin = tRRDmin_VALUE;

  // tFAW
  logic [31:0] tFAW;
  localparam logic [31:0] tFAW_VALUE = 32;
  assign tFAW = tFAW_VALUE;

  // is_ACT
  logic is_ACT;
  assign is_ACT = (current_cmd == ACT);

  // prev_ACT_seen
  logic prev_ACT_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_ACT_seen <= 1'b0;
    else if (is_ACT) prev_ACT_seen <= 1'b1;
  end

  // prev_ACT_cycle
  logic [31:0] prev_ACT_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_ACT_cycle <= '0;
    else if (is_ACT) prev_ACT_cycle <= current_cycle;
  end

  // sample
  logic sample;
  assign sample = is_ACT && prev_ACT_seen;

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_ACT_cycle;

  // Constraint: sample -> distance >= tRRD_S

  covergroup cg_activate_diff_bank_group_timing @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tRRD_S-1]};
        bins at_bound            = {tRRD_S};
        bins near_above          = {[tRRD_S+1 : tRRD_S+4]};
        bins far_above           = {[tRRD_S+5 : $]};
      }

      cp_cross: cross cp_sample, cp_distance, BG, BA;

    endgroup
    cg_activate_diff_bank_group_timing cg_inst = new();

endmodule