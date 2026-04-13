module chk_act_to_precharge_min_timing (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] RDA,
  input logic [3:0] ACT,
  input logic [3:0] PREpb,
  input logic [2:0] BG,
  input logic [1:0] BA,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  localparam int tRTP = 32;
  localparam int tRAS = 32;

  // is_ACT
  logic is_ACT;
  assign is_ACT = (current_cmd == ACT);

  // is_PREpb
  logic is_PREpb;
  assign is_PREpb = (current_cmd == PREpb);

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

  // prev_BG
  logic [2:0] prev_BG;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BG <= '0;
    else if (is_ACT) prev_BG <= BG;
  end

  // prev_BA
  logic [1:0] prev_BA;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BA <= '0;
    else if (is_ACT) prev_BA <= BA;
  end

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_ACT_cycle;

  // same_BG
  logic same_BG;
  assign same_BG = (BG == prev_BG);

  // same_BA
  logic same_BA;
  assign same_BA = (BA == prev_BA);

  // sample
  logic sample;
  assign sample = is_PREpb && prev_ACT_seen && same_BG && same_BA;

  // Constraint: sample -> distance >= tRAS

  covergroup cg_act_to_precharge_min_timing @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tRAS-1]};
        bins at_bound            = {tRAS};
        bins near_above          = {[tRAS+1 : tRAS+4]};
        bins far_above           = {[tRAS+5 : $]};
      }

      cp_cross: cross same_BG, same_BA;

    endgroup
    cg_act_to_precharge_min_timing cg_inst = new();

endmodule
