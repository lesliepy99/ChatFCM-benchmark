module chk_interleaved_access_not_supported (
  input  logic clk,
  input  logic rst_n,
  input logic [1:0] MR0_OP_1_0,
  input logic [3:0] current_cmd,
  input logic [31:0] current_cycle
);

  // MR0_OP_1_0
  localparam logic [1:0] MR0_OP_1_0_BL16         = 2'b00;
  localparam logic [1:0] MR0_OP_1_0_BC8_OTF      = 2'b01;
  localparam logic [1:0] MR0_OP_1_0_BL32         = 2'b10;
  localparam logic [1:0] MR0_OP_1_0_BL32_OTF     = 2'b11;

  // Burst_Length
  logic [1:0] Burst_Length;
  localparam logic [1:0] Burst_Length_BL16     = 2'b00;
  localparam logic [1:0] Burst_Length_BC8_OTF  = 2'b01;
  localparam logic [1:0] Burst_Length_BL32     = 2'b10;
  localparam logic [1:0] Burst_Length_BL32_OTF = 2'b11;
  assign Burst_Length = MR0_OP_1_0;

  // Access_Type_interleaved
  logic Access_Type_interleaved;
  assign Access_Type_interleaved = (current_cmd == CMD_interleaved);

  // Burst_Access_true
  logic Burst_Access_true;
  assign Burst_Access_true = (Burst_Length == Burst_Length_BC8_OTF) || 
                             (Burst_Length == Burst_Length_BL16) || 
                             (Burst_Length == Burst_Length_BL32) || 
                             (Burst_Length == Burst_Length_BL32_OTF);

  // Constraint: !(Access_Type_interleaved && Burst_Access_true)

  covergroup cg_interleaved_access_not_supported @(posedge clk);
      option.per_instance = 1;

      cp_Access_Type_interleaved: coverpoint Access_Type_interleaved {
        bins active   = {1};
        bins inactive = {0};
      }

      cp_Burst_Access_true: coverpoint Burst_Access_true {
        bins active   = {1};
        bins inactive = {0};
      }

      cx_exclusive: cross cp_Access_Type_interleaved, cp_Burst_Access_true {
        bins only_Access_Type_interleaved = binsof(cp_Access_Type_interleaved.active) && binsof(cp_Burst_Access_true.inactive);
        bins only_Burst_Access_true       = binsof(cp_Access_Type_interleaved.inactive) && binsof(cp_Burst_Access_true.active);
        bins neither                      = binsof(cp_Access_Type_interleaved.inactive) && binsof(cp_Burst_Access_true.inactive);
        illegal_bins both                 = binsof(cp_Access_Type_interleaved.active) && binsof(cp_Burst_Access_true.active);
      }

    endgroup
    cg_interleaved_access_not_supported cg_inst = new();

endmodule