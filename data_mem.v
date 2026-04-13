module data_mem(

    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [15:0] addr,       // memory address
    input  wire [15:0] wd,         // write data

    output reg  [15:0] rd          // read data
);

    // ------------------------------------------------------
    // Memory Declaration (256 locations × 16-bit)
    // ------------------------------------------------------
    reg [15:0] memory [0:255];
    integer index;

    // ------------------------------------------------------
    // Memory Initialization (Simulation Purpose)
    // ------------------------------------------------------
    initial begin
        for (index = 0; index < 256; index = index + 1) begin
            memory[index] = 16'd0;
        end
    end


    // ======================================================
    // Synchronous Write Operation
    // ======================================================
    always @(posedge clk) begin
        if (mem_write) begin
            memory[addr[7:0]] <= wd;
        end
    end


    // ======================================================
    // Combinational Read Operation
    // ======================================================
    always @(*) begin
        if (mem_read)
            rd = memory[addr[7:0]];
        else
            rd = 16'd0;
    end

endmodule