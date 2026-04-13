module chk_read_to_precharge_timing #(
  parameter int tRBTP = 4
)(
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] Read,
  input logic [3:0] Read32,
  input logic [3:0] PRE_Per_Bank_w_o_address_sample,
  input logic [1:0] BG,
  input logic [3:0] BA,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // is_Read
  logic is_Read;
  assign is_Read = (current_cmd == Read);

  // is_PRE_Per_Bank_w_o_address_sample
  logic is_PRE_Per_Bank_w_o_address_sample;
  assign is_PRE_Per_Bank_w_o_address_sample = (current_cmd == PRE_Per_Bank_w_o_address_sample);

  // prev_Read_seen
  logic prev_Read_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_Read_seen <= 1'b0;
    else if (is_Read) prev_Read_seen <= 1'b1;
  end

  // prev_Read_cycle
  logic [31:0] prev_Read_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_Read_cycle <= '0;
    else if (is_Read) prev_Read_cycle <= current_cycle;
  end

  // prev_BA
  logic [3:0] prev_BA;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_BA <= '0;
    else if (is_Read) prev_BA <= BA;
  end

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_Read_cycle;

  // same_BA
  logic same_BA;
  assign same_BA = (BA == prev_BA);

  // sample
  logic sample;
  assign sample = is_PRE_Per_Bank_w_o_address_sample && prev_Read_seen && same_BA;

  // Constraint: sample -> distance >= tRBTP

  covergroup cg_read_to_precharge_timing @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tRBTP-1]};
        bins at_bound            = {tRBTP};
        bins near_above          = {[tRBTP+1 : tRBTP+4]};
        bins far_above           = {[tRBTP+5 : $]};
      }

      cp_same_BA: coverpoint same_BA {
        bins match = {1};
        bins no_match = {0};
      }

      cross_cp: cross cp_sample, cp_distance, cp_same_BA;

    endgroup
    cg_read_to_precharge_timing cg_inst = new();

endmodule