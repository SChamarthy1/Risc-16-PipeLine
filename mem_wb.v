// Module Name : mem_wb
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// Pipeline register between the Memory (MEM) stage and the Write Back (WB)
// stage.
//
// It stores the results that will be written back into the register file.
// -----------------------------------------------------------------------------

module mem_wb(

    input  wire        clk,
    input  wire        reset,

    // Control Inputs
    input  wire        reg_write_in,
    input  wire        mem_to_reg_in,

    // Data Inputs
    input  wire [15:0] mem_data_in,
    input  wire [15:0] alu_res_in,
    input  wire [3:0]  rd_in,

    // Control Outputs
    output reg         reg_write,
    output reg         mem_to_reg,

    // Data Outputs
    output reg  [15:0] mem_data,
    output reg  [15:0] alu_res,
    output reg  [3:0]  rd
);

    always @(posedge clk or posedge reset) begin

        if (reset) begin
            reg_write  <= 1'b0;
            mem_to_reg <= 1'b0;

            mem_data <= 16'd0;
            alu_res  <= 16'd0;
            rd       <= 4'd0;
        end
        else begin
            // Transfer results to WB stage
            reg_write  <= reg_write_in;
            mem_to_reg <= mem_to_reg_in;

            mem_data <= mem_data_in;
            alu_res  <= alu_res_in;
            rd       <= rd_in;
        end
    end

endmodule