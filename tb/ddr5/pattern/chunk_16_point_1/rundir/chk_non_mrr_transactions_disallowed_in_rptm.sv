module chk_non_mrr_transactions_disallowed_in_rptm (
  input  logic clk,
  input  logic rst_n,
  input logic [0:0] MR2_OP_0,
  input logic [3:0] MRR,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR2_OP_0
  localparam logic [0:0] MR2_OP_0_Normal_Mode_Default = 1'b0;
  localparam logic [0:0] MR2_OP_0_Read_Preamble_Training = 1'b1;

  // Read_Preamble_Training_Mode
  logic [0:0] Read_Preamble_Training_Mode;
  localparam logic [0:0] Read_Preamble_Training_Mode_Normal_Mode_Default = 1'b0;
  localparam logic [0:0] Read_Preamble_Training_Mode_Read_Preamble_Training = 1'b1;
  assign Read_Preamble_Training_Mode = MR2_OP_0;

  // non_MRR_data_transaction
  logic non_MRR_data_transaction;
  assign non_MRR_data_transaction = (current_cmd != MRR);

  // Read_Preamble_Training_Mode_enabled
  logic Read_Preamble_Training_Mode_enabled;
  assign Read_Preamble_Training_Mode_enabled = (Read_Preamble_Training_Mode == Read_Preamble_Training_Mode_Read_Preamble_Training);

  // Constraint: Read_Preamble_Training_Mode_enabled -> !(non_MRR_data_transaction)

  covergroup cg_non_mrr_transactions_disallowed_in_rptm @(posedge clk);
      option.per_instance = 1;

      cp_Read_Preamble_Training_Mode_enabled: coverpoint Read_Preamble_Training_Mode_enabled {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_non_MRR_data_transaction: coverpoint non_MRR_data_transaction {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_Read_Preamble_Training_Mode_enabled, cp_non_MRR_data_transaction {
        bins only_Read_Preamble_Training_Mode_enabled = binsof(cp_Read_Preamble_Training_Mode_enabled.active) && binsof(cp_non_MRR_data_transaction.inactive);
        bins only_non_MRR_data_transaction = binsof(cp_Read_Preamble_Training_Mode_enabled.inactive) && binsof(cp_non_MRR_data_transaction.active);
        bins neither = binsof(cp_Read_Preamble_Training_Mode_enabled.inactive) && binsof(cp_non_MRR_data_transaction.inactive);
        illegal_bins both = binsof(cp_Read_Preamble_Training_Mode_enabled.active) && binsof(cp_non_MRR_data_transaction.active);
      }

    endgroup
    cg_non_mrr_transactions_disallowed_in_rptm cg_inst = new();

endmodule