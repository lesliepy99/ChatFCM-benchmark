module chk_read_to_precharge_min_spacing (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] RDA,
  input logic [3:0] PREpb,
  input logic [2:0] BG,
  input logic [1:0] BA,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  localparam int tRTP = 32;

  // is_RDA
  logic is_RDA;
  assign is_RDA = (current_cmd == RDA);

  // is_PREpb
  logic is_PREpb;
  assign is_PREpb = (current_cmd == PREpb);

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

  // prev_BA
  logic [1:0] prev_BA;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BA <= '0;
    else if (is_RDA) prev_BA <= BA;
  end

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_RDA_cycle;

  // same_BG
  logic same_BG;
  assign same_BG = (BG == prev_BG);

  // same_BA
  logic same_BA;
  assign same_BA = (BA == prev_BA);

  // sample
  logic sample;
  assign sample = is_PREpb && prev_RDA_seen && same_BG && same_BA;

  // Constraint: sample -> distance >= tRTP

  covergroup cg_read_to_precharge_min_spacing @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tRTP-1]};
        bins at_bound            = {tRTP};
        bins near_above          = {[tRTP+1 : tRTP+4]};
        bins far_above           = {[tRTP+5 : $]};
      }

      cp_cross: cross same_BG, same_BA;

    endgroup
    cg_read_to_precharge_min_spacing cg_inst = new();

endmodule
