
// Module Name : reg_file
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// This module implements the Register File of the RISC-16 processor.
// It contains 16 general-purpose registers, each 16 bits wide.
//
// The register file supports:
//  - Two simultaneous read operations (asynchronous read)
//  - One write operation (synchronous write)
//
// Inputs:
// clk  - System clock signal
// we   - Write enable signal
// rs1  - Source register address 1
// rs2  - Source register address 2
// rd   - Destination register address
// wd   - Data to be written into the destination register
//
// Outputs:
// rd1  - Data read from source register rs1
// rd2  - Data read from source register rs2
//
// Notes:
// - Reads are asynchronous (output updates immediately).
// - Writes occur only on the rising edge of the clock.
// -----------------------------------------------------------------------------

module reg_file(

    input  wire        clk,        // System clock
    input  wire        we,         // Register write enable
    input  wire [3:0]  rs1,        // Source register 1 address
    input  wire [3:0]  rs2,        // Source register 2 address
    input  wire [3:0]  rd,         // Destination register address
    input  wire [15:0] wd,         // Write data to register

    output wire [15:0] rd1,        // Data read from rs1
    output wire [15:0] rd2         // Data read from rs2
);

    // -------------------------------------------------------------------------
    // Register Bank
    // 16 registers each of 16-bit width
    // registers[0] to registers[15]
    // -------------------------------------------------------------------------
    reg [15:0] registers [0:15];

    integer index;

    // -------------------------------------------------------------------------
    // Initialization block (used only for simulation)
    // Sets all registers to zero at the start of simulation
    // -------------------------------------------------------------------------
    initial begin
        for (index = 0; index < 16; index = index + 1) begin
            registers[index] = 16'd0;
        end
    end

    // -------------------------------------------------------------------------
    // Asynchronous Read Logic
    // Read values from the register file immediately based on rs1 and rs2
    // -------------------------------------------------------------------------
    assign rd1 = registers[rs1];
    assign rd2 = registers[rs2];

    // -------------------------------------------------------------------------
    // Synchronous Write Logic
    // Write operation occurs only on the rising edge of the clock
    // if the write enable signal is active
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (we) begin
            registers[rd] <= wd;   // Write data into destination register
        end
    end

endmodule