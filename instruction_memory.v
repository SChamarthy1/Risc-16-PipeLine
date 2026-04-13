module instruction_memory (

    input  wire [15:0] addr,     // Program Counter Address
    output reg  [15:0] instr     // Instruction Output
);

    // 256 x 16-bit memory
    reg [15:0] mem [0:255];

    // ==================================================
    // Program Initialization
    // ==================================================
    initial begin
        $readmemh("program.mem", mem);
    end

    // ==================================================
    // Combinational Read
    // ==================================================
    always @(*) begin
        instr = mem[addr[15:1]];   // Word aligned access
    end

endmodule