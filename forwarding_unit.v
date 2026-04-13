// Module Name : forwarding_unit
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// This module implements the forwarding (bypassing) logic used in the
// pipelined RISC-16 processor.
//
// Forwarding is used to resolve data hazards by sending the result of a
// previous instruction directly to the ALU inputs instead of waiting for
// the value to be written back to the register file.
//
// The forwarding unit checks whether the source registers of the current
// instruction in the EX stage match the destination registers of instructions
// in later pipeline stages (EX/MEM or MEM/WB).
//
// Based on this comparison, it generates control signals to select the
// correct forwarded data.
//
// Inputs:
// ex_mem_regwrite  - Indicates EX/MEM stage instruction writes to register
// mem_wb_regwrite  - Indicates MEM/WB stage instruction writes to register
// ex_mem_rd        - Destination register of EX/MEM stage instruction
// mem_wb_rd        - Destination register of MEM/WB stage instruction
// id_ex_rs1        - Source register 1 of instruction in EX stage
// id_ex_rs2        - Source register 2 of instruction in EX stage
//
// Outputs:
// forwardA         - Forwarding control for ALU input A
// forwardB         - Forwarding control for ALU input B
//
// Forwarding Control Encoding:
// 00 -> No forwarding (use register file value)
// 10 -> Forward result from EX/MEM stage
// 01 -> Forward result from MEM/WB stage
// -----------------------------------------------------------------------------

module forwarding_unit(

    input  wire        ex_mem_regwrite,   // Register write signal from EX/MEM stage
    input  wire        mem_wb_regwrite,   // Register write signal from MEM/WB stage
    input  wire [3:0]  ex_mem_rd,         // Destination register in EX/MEM stage
    input  wire [3:0]  mem_wb_rd,         // Destination register in MEM/WB stage
    input  wire [3:0]  id_ex_rs1,         // Source register 1 in ID/EX stage
    input  wire [3:0]  id_ex_rs2,         // Source register 2 in ID/EX stage

    output reg  [1:0]  forwardA,          // Forwarding control signal for ALU input A
    output reg  [1:0]  forwardB           // Forwarding control signal for ALU input B
);

    // -------------------------------------------------------------------------
    // Combinational Logic for Forwarding Decision
    // -------------------------------------------------------------------------
    always @(*) begin

        // Default condition: No forwarding
        // ALU inputs will come directly from register file
        forwardA = 2'b00;
        forwardB = 2'b00;

        // =====================================================================
        // Forwarding Decision for Source Register 1 (ALU input A)
        // =====================================================================

        // Check if EX/MEM stage instruction writes to the register
        // and the destination register matches the current source register
        if (ex_mem_regwrite &&
            (ex_mem_rd != 4'd0) &&
            (ex_mem_rd == id_ex_rs1)) begin

            // Forward result from EX/MEM stage
            forwardA = 2'b10;

        end

        // Otherwise check MEM/WB stage for forwarding
        else if (mem_wb_regwrite &&
                 (mem_wb_rd != 4'd0) &&
                 (mem_wb_rd == id_ex_rs1)) begin

            // Forward result from MEM/WB stage
            forwardA = 2'b01;
        end


        // =====================================================================
        // Forwarding Decision for Source Register 2 (ALU input B)
        // =====================================================================

        if (ex_mem_regwrite &&
            (ex_mem_rd != 4'd0) &&
            (ex_mem_rd == id_ex_rs2)) begin

            // Forward result from EX/MEM stage
            forwardB = 2'b10;

        end

        // Otherwise check MEM/WB stage
        else if (mem_wb_regwrite &&
                 (mem_wb_rd != 4'd0) &&
                 (mem_wb_rd == id_ex_rs2)) begin

            // Forward result from MEM/WB stage
            forwardB = 2'b01;
        end

    end

endmodule