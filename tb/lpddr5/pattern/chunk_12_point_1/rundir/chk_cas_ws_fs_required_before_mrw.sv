module chk_cas_ws_fs_required_before_mrw (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] MRW_1,
  input logic [3:0] CAS,
  input logic [0:0] WS_FS,
  input logic [3:0] current_cmd
);

  // is_MRW_1
  logic is_MRW_1;
  assign is_MRW_1 = (current_cmd == MRW_1);

  // is_CAS
  logic is_CAS;
  assign is_CAS = (current_cmd == CAS);

  // is_WS_FS_CAS
  logic is_WS_FS_CAS;
  assign is_WS_FS_CAS = is_CAS && WS_FS;

  // sync_ws_fs_before_mrw
  logic sync_ws_fs_before_mrw;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) sync_ws_fs_before_mrw <= 1'b0;
    else if (is_WS_FS_CAS) sync_ws_fs_before_mrw <= 1'b1;
  end

  // Constraint: is_MRW_1 -> sync_ws_fs_before_mrw

  covergroup cg_cas_ws_fs_required_before_mrw @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_MRW_1 {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint sync_ws_fs_before_mrw {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_cas_ws_fs_required_before_mrw cg_inst = new();

endmodule