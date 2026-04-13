module chk_read_after_write_gap #(
  parameter int tWTR = 4
)(
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] Read,
  input logic [3:0] Write,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // is_Write
  logic is_Write;
  assign is_Write = (current_cmd == Write);

  // is_Read
  logic is_Read;
  assign is_Read = (current_cmd == Read);

  // prev_Write_seen
  logic prev_Write_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_Write_seen <= 1'b0;
    else if (is_Write) prev_Write_seen <= 1'b1;
  end

  // prev_Write_cycle
  logic [31:0] prev_Write_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_Write_cycle <= '0;
    else if (is_Write) prev_Write_cycle <= current_cycle;
  end

  // sample
  logic sample;
  assign sample = is_Read && prev_Write_seen;

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_Write_cycle;

  // Constraint: sample -> distance >= tWTR

  covergroup cg_read_after_write_gap @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tWTR-1]};
        bins at_bound            = {tWTR};
        bins near_above          = {[tWTR+1 : tWTR+4]};
        bins far_above           = {[tWTR+5 : $]};
      }

    endgroup
    cg_read_after_write_gap cg_inst = new();

endmodule