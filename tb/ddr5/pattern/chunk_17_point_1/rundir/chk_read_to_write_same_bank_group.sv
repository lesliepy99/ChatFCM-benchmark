module chk_read_to_write_same_bank_group (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] RDA,
  input logic [3:0] WR,
  input logic [2:0] BG,
  input logic [1:0] BA,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  localparam int tCCD_L_RTW = 5;

  // is_RDA
  logic is_RDA;
  assign is_RDA = (current_cmd == RDA);

  // is_WR
  logic is_WR;
  assign is_WR = (current_cmd == WR);

  // prev_RDA_seen
  logic prev_RDA_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_RDA_seen <= 1'b0;
    else if (is_RDA) prev_RDA_seen <= 1'b1;
  end

  // prev_RDA_cycle
  logic [31:0] prev_RDA_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_RDA_cycle <= '0;
    else if (is_RDA) prev_RDA_cycle <= current_cycle;
  end

  // prev_BG
  logic [2:0] prev_BG;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BG <= '0;
    else if (is_RDA) prev_BG <= BG;
  end

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_RDA_cycle;

  // same_BG
  logic same_BG;
  assign same_BG = (BG == prev_BG);

  // sample
  logic sample;
  assign sample = is_WR && prev_RDA_seen && same_BG;

  // Constraint: sample -> distance >= tCCD_L_RTW

  covergroup cg_read_to_write_same_bank_group @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tCCD_L_RTW-1]};
        bins at_bound            = {tCCD_L_RTW};
        bins near_above          = {[tCCD_L_RTW+1 : tCCD_L_RTW+4]};
        bins far_above           = {[tCCD_L_RTW+5 : $]};
      }

      cp_same_BG: coverpoint same_BG {
        bins same = {1};
        bins different = {0};
      }

      cross_cp: cross cp_distance, cp_same_BG;

    endgroup
    cg_read_to_write_same_bank_group cg_inst = new();

endmodule