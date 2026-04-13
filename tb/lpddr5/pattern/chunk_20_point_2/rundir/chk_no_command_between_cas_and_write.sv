module chk_no_command_between_cas_and_write (
  input  logic clk,
  input  logic rst_n,
  input logic [3:0] CAS,
  input logic [3:0] Write,
  input logic [0:0] WS_WR,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // cas_ws_wr_1
  logic cas_ws_wr_1;
  assign cas_ws_wr_1 = (current_cmd == CAS) && (WS_WR == 1);

  // command_between_cas_and_write
  logic command_between_cas_and_write;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) command_between_cas_and_write <= 1'b0;
    else if (cas_ws_wr_1 || (command_between_cas_and_write && current_cmd != Write)) command_between_cas_and_write <= cas_ws_wr_1 ? 1'b0 : (command_between_cas_and_write || (current_cmd != Write));
  end

  // Constraint: !(cas_ws_wr_1 && command_between_cas_and_write)

  covergroup cg_no_command_between_cas_and_write @(posedge clk);
      option.per_instance = 1;

      cp_cas_ws_wr_1: coverpoint cas_ws_wr_1 {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_command_between_cas_and_write: coverpoint command_between_cas_and_write {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_cas_ws_wr_1, cp_command_between_cas_and_write {
        bins only_cas_ws_wr_1        = binsof(cp_cas_ws_wr_1.active)   && binsof(cp_command_between_cas_and_write.inactive);
        bins only_command_between    = binsof(cp_cas_ws_wr_1.inactive) && binsof(cp_command_between_cas_and_write.active);
        bins neither                 = binsof(cp_cas_ws_wr_1.inactive) && binsof(cp_command_between_cas_and_write.inactive);
        illegal_bins both            = binsof(cp_cas_ws_wr_1.active)   && binsof(cp_command_between_cas_and_write.active);
      }

    endgroup
    cg_no_command_between_cas_and_write cg_inst = new();

endmodule