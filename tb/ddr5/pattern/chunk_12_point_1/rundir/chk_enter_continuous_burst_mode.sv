module chk_enter_continuous_burst_mode (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR25_OP_3,
  input logic [3:0] current_cmd
);

  // MR25_OP_3
  localparam logic [0:0] MR25_OP_3_MRR_COMMAND_BASED = 1'b0;
  localparam logic [0:0] MR25_OP_3_CONTINUOUS_BURST_OUTPUT = 1'b1;

  // mr25_op_3_is_1
  logic mr25_op_3_is_1;
  assign mr25_op_3_is_1 = (MR25_OP_3 == MR25_OP_3_CONTINUOUS_BURST_OUTPUT);

  // continuous_burst_mode_active
  logic continuous_burst_mode_active;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) continuous_burst_mode_active <= 1'b0;
    else if (mr25_op_3_is_1) continuous_burst_mode_active <= 1'b1;
  end

  // Constraint: mr25_op_3_is_1 -> continuous_burst_mode_active

  covergroup cg_enter_continuous_burst_mode @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint mr25_op_3_is_1 {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint continuous_burst_mode_active {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_enter_continuous_burst_mode cg_inst = new();

endmodule