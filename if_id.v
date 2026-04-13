// Module Name : if_id
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// This module implements the pipeline register between the Instruction
// Fetch (IF) stage and the Instruction Decode (ID) stage.
//
// It stores the fetched instruction and the corresponding PC value.
// The register supports pipeline stalling using the write_en signal.
//
// Inputs:
// clk        - System clock
// reset      - Asynchronous reset
// write_en   - Pipeline register enable signal (stall control)
// instr_in   - Instruction fetched from instruction memory
// pc_in      - Program counter value from IF stage
//
// Outputs:
// instr_out  - Latched instruction passed to ID stage
// pc_out     - Latched PC value passed to ID stage
// -----------------------------------------------------------------------------

module if_id(

    input  wire        clk,         // System clock
    input  wire        reset,       // Asynchronous reset
    input  wire        write_en,    // Enable signal for pipeline update
    input  wire [15:0] instr_in,    // Instruction from IF stage
    input  wire [15:0] pc_in,       // PC value from IF stage

    output reg  [15:0] instr_out,   // Stored instruction for ID stage
    output reg  [15:0] pc_out       // Stored PC value for ID stage
);

    // Sequential pipeline register
    always @(posedge clk or posedge reset) begin

        if (reset) begin
            // Clear pipeline values during reset
            instr_out <= 16'd0;
            pc_out    <= 16'd0;
        end
        else if (write_en) begin
            // Normal pipeline operation
            instr_out <= instr_in;
            pc_out    <= pc_in;
        end
        // If write_en = 0 → pipeline stage is stalled
    end

endmodule