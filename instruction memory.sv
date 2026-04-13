
// Module Name : instruction_memory
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// This module implements the instruction memory for the RISC-16 processor.
// It stores program instructions and outputs the instruction corresponding
// to the current Program Counter (PC) address.
//
// Features:
// - 256 memory locations
// - Each location stores a 16-bit instruction
// - Memory initialized to 0 to avoid X propagation
// - Program loaded from external file "program.mem"
// -----------------------------------------------------------------------------

module instruction_memory (

    input  wire [15:0] addr,     // Address from Program Counter
    output reg  [15:0] instr     // Instruction fetched from memory

);
    // -------------------------------------------------------------
    // Instruction Memory Declaration
    // -------------------------------------------------------------
    reg [15:0] mem [0:255];

    // -------------------------------------------------------------
    // Memory Initialization
    // First initialize memory with 0 to prevent X values
    // Then load instructions from program.mem
    // -------------------------------------------------------------
    integer i;

    initial begin

        // Initialize entire memory to 0
        for(i = 0; i < 256; i = i + 1)
        begin
            mem[i] = 16'h0000;
        end

        // Load program from external memory file
        $readmemh("program.mem", mem);

    end


    // -------------------------------------------------------------
    // Instruction Fetch Logic
    // Word aligned addressing (ignore addr[0])
    // -------------------------------------------------------------
    always @(*) begin
        instr = mem[addr[15:1]];
    end

endmodule