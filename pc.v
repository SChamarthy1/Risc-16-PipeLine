// Module Name : pc
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// This module implements the Program Counter (PC) of the processor.
// The PC holds the address of the current instruction being fetched.
//
// Features:
// - Updates on the rising edge of the clock
// - Asynchronous reset support
// - PC update can be stalled using the pc_write control signal
//
// Inputs:
// clk       - System clock
// reset     - Asynchronous reset signal
// pc_write  - Write enable for PC (used by hazard detection unit)
// pc_in     - Next program counter value
//
// Outputs:
// pc_out    - Current program counter value
//
// Notes:
// - When pc_write = 0, the PC holds its current value (pipeline stall).
// - Used in combination with hazard detection to control instruction flow.
// -----------------------------------------------------------------------------

module pc(

    input  wire        clk,        // System clock
    input  wire        reset,      // Asynchronous reset signal
    input  wire        pc_write,   // PC write enable (stall control)
    input  wire [15:0] pc_in,      // Next PC value
    output reg  [15:0] pc_out      // Current PC value
);

    // -------------------------------------------------------------------------
    // Sequential Logic for Program Counter Update
    // -------------------------------------------------------------------------
    always @(posedge clk or posedge reset) begin

        if (reset) begin
            // Reset PC to start execution from address 0
            pc_out <= 16'd0;
        end

        else if (pc_write) begin
            // Update PC only when write enable is active
            // This allows hazard unit to stall the pipeline
            pc_out <= pc_in;
        end

        // If pc_write = 0:
        // PC retains its current value (stall condition)

    end

endmodule