// Module Name : ex_mem
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// Pipeline register between the Execute (EX) stage and the Memory (MEM) stage.
//
// It stores ALU results and control signals required for memory operations.
// -----------------------------------------------------------------------------

module ex_mem (

    input  wire        clk,
    input  wire        reset,

    // Control Inputs
    input  wire        reg_write_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    input  wire        mem_to_reg_in,

    // Data Inputs
    input  wire [15:0] alu_res_in,
    input  wire [15:0] rd2_in,
    input  wire [3:0]  rd_in,

    // Control Outputs
    output reg         reg_write,
    output reg         mem_read,
    output reg         mem_write,
    output reg         mem_to_reg,

    // Data Outputs
    output reg  [15:0] alu_res,
    output reg  [15:0] rd2,
    output reg  [3:0]  rd
);

    always @(posedge clk or posedge reset) begin

        if (reset) begin
            reg_write  <= 1'b0;
            mem_read   <= 1'b0;
            mem_write  <= 1'b0;
            mem_to_reg <= 1'b0;

            alu_res <= 16'd0;
            rd2     <= 16'd0;
            rd      <= 4'd0;
        end
        else begin
            // Transfer signals to MEM stage
            reg_write  <= reg_write_in;
            mem_read   <= mem_read_in;
            mem_write  <= mem_write_in;
            mem_to_reg <= mem_to_reg_in;

            alu_res <= alu_res_in;
            rd2     <= rd2_in;
            rd      <= rd_in;
        end
    end

endmodule