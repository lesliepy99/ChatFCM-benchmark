module chk_masked_write_tccdmw_constraint #(
  parameter int tCCDMW = 4
)(
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] MWR,
  input logic [1:0] MR3_OP_4_3,
  input logic [1:0] BG,
  input logic [3:0] BA,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR3_OP_4_3
  localparam logic [1:0] MR3_OP_4_3_BG       = 2'b00;
  localparam logic [1:0] MR3_OP_4_3_8B       = 2'b01;
  localparam logic [1:0] MR3_OP_4_3_16B      = 2'b10;
  localparam logic [1:0] MR3_OP_4_3_Reserved = 2'b11;

  // bank_mode
  logic [1:0] bank_mode;
  localparam logic [1:0] bank_mode_BG  = 2'b00;
  localparam logic [1:0] bank_mode_8B  = 2'b01;
  localparam logic [1:0] bank_mode_16B = 2'b10;
  assign bank_mode = MR3_OP_4_3;

  // is_MWR
  logic is_MWR;
  assign is_MWR = (current_cmd == MWR);

  // is_bg_mode
  logic is_bg_mode;
  assign is_bg_mode = (bank_mode == bank_mode_BG);

  // prev_MWR_seen
  logic prev_MWR_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_MWR_seen <= 1'b0;
    else if (is_MWR && is_bg_mode) prev_MWR_seen <= 1'b1;
  end

  // prev_MWR_cycle
  logic [31:0] prev_MWR_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_MWR_cycle <= '0;
    else if (is_MWR && is_bg_mode) prev_MWR_cycle <= current_cycle;
  end

  // prev_BG
  logic [1:0] prev_BG;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BG <= '0;
    else if (is_MWR && is_bg_mode) prev_BG <= BG;
  end

  // prev_BA
  logic [3:0] prev_BA;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BA <= '0;
    else if (is_MWR && is_bg_mode) prev_BA <= BA;
  end

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_MWR_cycle;

  // same_BG
  logic same_BG;
  assign same_BG = (BG == prev_BG);

  // same_BA
  logic same_BA;
  assign same_BA = (BA == prev_BA);

  // sample
  logic sample;
  assign sample = is_MWR && prev_MWR_seen && is_bg_mode && same_BG && same_BA;

  // Constraint: sample -> distance >= tCCDMW

  covergroup cg_masked_write_tccdmw_constraint @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tCCDMW-1]};
        bins at_bound            = {tCCDMW};
        bins near_above          = {[tCCDMW+1 : tCCDMW+4]};
        bins far_above           = {[tCCDMW+5 : $]};
      }

      cp_cross: cross same_BG, same_BA;

    endgroup
    cg_masked_write_tccdmw_constraint cg_inst = new();

endmodule