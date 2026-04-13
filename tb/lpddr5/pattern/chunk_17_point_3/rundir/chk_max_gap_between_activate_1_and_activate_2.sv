module chk_max_gap_between_activate_1_and_activate_2 (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT_1,
  input logic [3:0] ACT_2,
  input logic [3:0] CAS,
  input logic [3:0] Write,
  input logic [3:0] MWR,
  input logic [3:0] Read,
  input logic [3:0] PRE_Per_Bank_All_Banks,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // is_ACT_1
  logic is_ACT_1;
  assign is_ACT_1 = (current_cmd == ACT_1);

  // is_ACT_2
  logic is_ACT_2;
  assign is_ACT_2 = (current_cmd == ACT_2);

  // prev_ACT_1_seen
  logic prev_ACT_1_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_ACT_1_seen <= 1'b0;
    else if (is_ACT_1) prev_ACT_1_seen <= 1'b1;
  end

  // prev_ACT_1_cycle
  logic [31:0] prev_ACT_1_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_ACT_1_cycle <= '0;
    else if (is_ACT_1) prev_ACT_1_cycle <= current_cycle;
  end

  // sample
  logic sample;
  assign sample = is_ACT_2 && prev_ACT_1_seen;

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_ACT_1_cycle;

  // Constraint: sample -> distance <= 8

  covergroup cg_max_gap_between_activate_1_and_activate_2 @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        bins below_bound         = {[0 : 8-1]};
        bins at_bound            = {8};
        illegal_bins above_bound = {[8+1 : $]};
      }

    endgroup
    cg_max_gap_between_activate_1_and_activate_2 cg_inst = new();

endmodule