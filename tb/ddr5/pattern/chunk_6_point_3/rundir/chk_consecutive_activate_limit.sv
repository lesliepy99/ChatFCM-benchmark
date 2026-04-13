module chk_consecutive_activate_limit (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] ACT,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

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

  // Constraint: sample -> distance <= tFAW

  covergroup cg_consecutive_activate_limit @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        bins below_bound         = {[0 : tFAW-1]};
        bins at_bound            = {tFAW};
        illegal_bins above_bound = {[tFAW+1 : $]};
      }

    endgroup
    cg_consecutive_activate_limit cg_inst = new();

endmodule