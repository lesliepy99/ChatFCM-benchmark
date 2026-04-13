module chk_read_write_after_activate #(
  parameter int tRCD = 2
)(
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR3_OP_4_3,
  input logic [3:0] ACT_2,
  input logic [3:0] Read,
  input logic [3:0] Write,
  input logic [3:0] MWR,
  input logic [1:0] BG,
  input logic [3:0] BA,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR3_OP_4_3
  localparam logic [1:0] MR3_OP_4_3_BG_Mode  = 2'b00;
  localparam logic [1:0] MR3_OP_4_3_8B_Mode  = 2'b01;
  localparam logic [1:0] MR3_OP_4_3_16B_Mode = 2'b10;
  localparam logic [1:0] MR3_OP_4_3_Reserved = 2'b11;

  // bank_mode
  logic [1:0] bank_mode;
  localparam logic [1:0] bank_mode_BG_Mode  = 2'b00;
  localparam logic [1:0] bank_mode_8B_Mode  = 2'b01;
  localparam logic [1:0] bank_mode_16B_Mode = 2'b10;
  assign bank_mode = MR3_OP_4_3;

  // is_ACT_2
  logic is_ACT_2;
  assign is_ACT_2 = (current_cmd == ACT_2);

  // is_Read_or_Write_or_MWR
  logic is_Read_or_Write_or_MWR;
  assign is_Read_or_Write_or_MWR = (current_cmd == Read) || (current_cmd == Write) || (current_cmd == MWR);

  // prev_ACT_2_seen
  logic prev_ACT_2_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_ACT_2_seen <= 1'b0;
    else if (is_ACT_2) prev_ACT_2_seen <= 1'b1;
  end

  // prev_ACT_2_cycle
  logic [31:0] prev_ACT_2_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_ACT_2_cycle <= '0;
    else if (is_ACT_2) prev_ACT_2_cycle <= current_cycle;
  end

  // sample
  logic sample;
  assign sample = is_Read_or_Write_or_MWR && prev_ACT_2_seen;

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_ACT_2_cycle;

  // Constraint: sample -> distance >= tRCD

  covergroup cg_read_write_after_activate @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tRCD-1]};
        bins at_bound            = {tRCD};
        bins near_above          = {[tRCD+1 : tRCD+4]};
        bins far_above           = {[tRCD+5 : $]};
      }

      cp_bank_mode: coverpoint bank_mode {
        bins BG_Mode  = {bank_mode_BG_Mode};
        bins is_8B_Mode  = {bank_mode_8B_Mode};
        bins is_16B_Mode = {bank_mode_16B_Mode};
      }

      cross_distance_bank_mode: cross cp_distance, cp_bank_mode;

    endgroup
    cg_read_write_after_activate cg_inst = new();

endmodule