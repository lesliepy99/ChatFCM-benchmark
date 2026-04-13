module chk_wck_sync_before_mwr (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] MWR,
  input logic [3:0] CAS,
  input logic [0:0] WS_FS,
  input logic [3:0] current_cmd
);

  // is_MWR
  logic is_MWR;
  assign is_MWR = (current_cmd == MWR);

  // is_CAS
  logic is_CAS;
  assign is_CAS = (current_cmd == CAS);

  // is_WS_FS_CAS
  logic is_WS_FS_CAS;
  assign is_WS_FS_CAS = is_CAS && WS_FS;

  // sync_wck_before_mwr
  logic sync_wck_before_mwr;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) sync_wck_before_mwr <= 1'b0;
    else if (is_WS_FS_CAS) sync_wck_before_mwr <= 1'b1;
  end

  // Constraint: is_MWR -> sync_wck_before_mwr

  covergroup cg_wck_sync_before_mwr @(posedge clk);
      option.per_instance = 1;

      cp_condition: coverpoint is_MWR {
        bins true_case  = {1};
        bins false_case = {0};
      }
      cp_consequence: coverpoint sync_wck_before_mwr {
        bins holds = {1};
        bins fails = {0};
      }
      cx_cond_x_cons: cross cp_condition, cp_consequence {
        illegal_bins violation =
          binsof(cp_condition.true_case) && binsof(cp_consequence.fails);
      }

    endgroup
    cg_wck_sync_before_mwr cg_inst = new();

endmodule