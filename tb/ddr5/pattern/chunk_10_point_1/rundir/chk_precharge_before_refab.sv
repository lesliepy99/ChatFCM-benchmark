module chk_precharge_before_refab (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR4_OP_4,
  input logic [3:0] REFab,
  input logic [3:0] PREpb,
  input logic [3:0] PREab,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR4_OP_4
  localparam logic [0:0] MR4_OP_4_Normal_Refresh_Mode_tRFC1 = 1'b0;
  localparam logic [0:0] MR4_OP_4_Fine_Granularity_Refresh_Mode_tRFC2 = 1'b1;

  // tRP
  localparam int tRP = 12;

  // Normal_Refresh_Mode
  logic [0:0] Normal_Refresh_Mode;
  localparam logic [0:0] Normal_Refresh_Mode_Normal_Refresh_Mode_tRFC1 = 1'b0;
  assign Normal_Refresh_Mode = MR4_OP_4;

  // Fine_Granularity_Refresh_Mode
  logic [0:0] Fine_Granularity_Refresh_Mode;
  localparam logic [0:0] Fine_Granularity_Refresh_Mode_Normal_Refresh_Mode_tRFC1 = 1'b0;
  localparam logic [0:0] Fine_Granularity_Refresh_Mode_Fine_Granularity_Refresh_Mode_tRFC2 = 1'b1;
  assign Fine_Granularity_Refresh_Mode = MR4_OP_4;

  // is_PREab
  logic is_PREab;
  assign is_PREab = (current_cmd == PREab);

  // is_REFab
  logic is_REFab;
  assign is_REFab = (current_cmd == REFab);

  // prev_PREab_seen
  logic prev_PREab_seen;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_PREab_seen <= 1'b0;
    else if (is_PREab) prev_PREab_seen <= 1'b1;
  end

  // prev_PREab_cycle
  logic [31:0] prev_PREab_cycle;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) prev_PREab_cycle <= '0;
    else if (is_PREab) prev_PREab_cycle <= current_cycle;
  end

  // sample
  logic sample;
  assign sample = is_REFab && prev_PREab_seen;

  // distance
  logic [31:0] distance;
  assign distance = current_cycle - prev_PREab_cycle;

  // Constraint: sample -> distance >= tRP

  covergroup cg_precharge_before_refab @(posedge clk);
      option.per_instance = 1;

      cp_sample: coverpoint sample {
        bins fired = {1};
      }

      cp_distance: coverpoint distance iff (sample) {
        illegal_bins below_bound = {[0 : tRP-1]};
        bins at_bound            = {tRP};
        bins near_above          = {[tRP+1 : tRP+4]};
        bins far_above           = {[tRP+5 : $]};
      }

    endgroup
    cg_precharge_before_refab cg_inst = new();

endmodule