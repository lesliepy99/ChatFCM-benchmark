module chk_mrw_after_timing #(
  parameter int tWCKENL_FS = 1,
  parameter int tWCKPRE_static = 4
)(
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] MRW_1,
  input logic [3:0] CAS,
  input logic [0:0] WS_FS,
  input logic [0:0] MR46_OP_1,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR46_OP_1
  localparam logic [0:0] MR46_OP_1_Disabled = 1'b0;
  localparam logic [0:0] MR46_OP_1_RDQS_toggle_mode_Enabled = 1'b1;

  // is_bg_mode
  logic is_bg_mode;
  assign is_bg_mode = (MR46_OP_1 == MR46_OP_1_RDQS_toggle_mode_Enabled);

  // is_CAS_with_WS_FS
  logic is_CAS_with_WS_FS;
  assign is_CAS_with_WS_FS = (current_cmd == CAS) && WS_FS;

  // is_MRW_1
  logic is_MRW_1;
  assign is_MRW_1 = (current_cmd == MRW_1);

  // prev_CAS_with_WS_FS_seen
  logic prev_CAS_with_WS_FS_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_CAS_with_WS_FS_seen <= 1'b0;
    else if (is_CAS_with_WS_FS) prev_CAS_with_WS_FS_seen <= 1'b1;
  end

  // prev_CAS_with_WS_FS_cycle
  logic [31:0] prev_CAS_with_WS_FS_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_CAS_with_WS_FS_cycle <= '0;
    else if (is_CAS_with_WS_FS) prev_CAS_with_WS_FS_cycle <= current_cycle;
  end

  // sample
  logic sample;
  assign sample = is_MRW_1 && prev_CAS_with_WS_FS_seen && is_bg_mode;

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_CAS_with_WS_FS_cycle;

  // Constraint: sample -> distance >= tWCKENL_FS + tWCKPRE_static

  covergroup cg_mrw_after_timing @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tWCKENL_FS + tWCKPRE_static - 1]};
        bins at_bound            = {tWCKENL_FS + tWCKPRE_static};
        bins near_above          = {[tWCKENL_FS + tWCKPRE_static + 1 : tWCKENL_FS + tWCKPRE_static + 4]};
        bins far_above           = {[tWCKENL_FS + tWCKPRE_static + 5 : $]};
      }

      cp_cross: cross cp_sample, cp_distance, is_bg_mode;

    endgroup
    cg_mrw_after_timing cg_inst = new();

endmodule