`timescale 1ns/1ps

//=====================================================
// Testbench: RISC-16 Processor with Forwarding & Hazards
// Feature: Self-checking, table view, and color-coded highlights
//=====================================================

module tb_risc16_highlighted_table;

    // -----------------------------
    // Clock and Reset
    // -----------------------------
    reg clk;
    reg rst;

    // -----------------------------
    // Processor signals
    // -----------------------------
    wire [15:0] PC;             // Program Counter
    wire [15:0] instruction;    // Current instruction
    wire forwardA, forwardB;    // Forwarding signals
    wire stall;                 // Hazard stall signal
    wire [15:0] regfile_out [0:7]; // Registers R0-R7

    // -----------------------------
    // Variables for instruction tracking
    // -----------------------------
    integer i, j;
    integer instr_count = 0;    // Tracks number of instructions executed
    integer error_count = 0;    // Tracks number of register mismatches

    // Arrays to store pipeline data for table
    reg [15:0] table_PC [0:255];          // PC for each instruction
    reg [15:0] table_instr [0:255];       // Instruction for each cycle
    reg [15:0] table_regs [0:7][0:255];   // Registers R0-R7 snapshot
    reg table_forwardA [0:255];           // Forwarding A flag
    reg table_forwardB [0:255];           // Forwarding B flag
    reg table_stall [0:255];              // Stall flag

    // Expected registers for self-checking (from file)
    reg [15:0] expected_regs [0:7][0:255];

    // -----------------------------
    // Instantiate the RISC-16 Processor
    // -----------------------------
    risc16_forwarding DUT (
        .clk(clk),
        .rst(rst),
        .PC(PC),
        .instruction(instruction),
        .forwardA(forwardA),
        .forwardB(forwardB),
        .stall(stall)
        // regfile_out connected internally in DUT
    );

    // -----------------------------
    // Clock generation (10ns period)
    // -----------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // -----------------------------
    // Load expected register values
    // -----------------------------
    initial begin
        // File format: Each line = 8 hex values for R0-R7 after instruction
        $readmemh("expected_regs.mem", expected_regs);
    end

    // -----------------------------
    // Reset and simulation control
    // -----------------------------
    initial begin
        rst = 1;
        #20;        // Hold reset for 20ns
        rst = 0;

        #1000;      // Run simulation long enough for all instructions

        // -----------------------------
        // Print final instruction table
        // -----------------------------
        $display("\nInstruction Table Summary (highlighted):");
        $display("Instr# | PC   | Instruction | FwdA | FwdB | Stall | R0   R1   R2   R3   R4   R5   R6   R7");

        for(j = 1; j <= instr_count; j=j+1) begin
            // Print PC and instruction
            $write("%3d    | %h | %h | ", j, table_PC[j], table_instr[j]);

            // Highlight forwarding/stall: Green for forwarding, Yellow for stall
            $write("%s%b%s | %s%b%s | %s%b%s | ",
                   table_forwardA[j] ? "\033[32m" : "\033[0m", table_forwardA[j], "\033[0m",
                   table_forwardB[j] ? "\033[32m" : "\033[0m", table_forwardB[j], "\033[0m",
                   table_stall[j]   ? "\033[33m" : "\033[0m", table_stall[j], "\033[0m");

            // Print registers with error highlight (Red background for mismatches)
            for(i=0;i<8;i=i+1) begin
                if(table_regs[i][j] !== expected_regs[i][j])
                    $write("\033[41m%h\033[0m ", table_regs[i][j]); // Red highlight
                else
                    $write("%h ", table_regs[i][j]);
            end
            $write("\n");
        end

        // Summary of errors
        if(error_count == 0)
            $display("\nAll instructions executed correctly! ✅");
        else
            $display("\nSimulation finished with %0d errors ❌", error_count);

        $finish;
    end

    // -----------------------------
    // Track instruction execution per clock
    // -----------------------------
    always @(posedge clk) begin
        if(!rst) begin
            instr_count = instr_count + 1;

            // Save current state to table
            table_PC[instr_count] = PC;
            table_instr[instr_count] = instruction;
            table_forwardA[instr_count] = forwardA;
            table_forwardB[instr_count] = forwardB;
            table_stall[instr_count] = stall;
            for(i=0;i<8;i=i+1) table_regs[i][instr_count] = DUT.regfile[i];

            // Check registers against expected values
            for(i=0;i<8;i=i+1) begin
                if(DUT.regfile[i] !== expected_regs[i][instr_count]) begin
                    $display("\033[31mERROR at instr #%0d, PC=%h: R%0d = %h, expected %h\033[0m", 
                             instr_count, PC, i, DUT.regfile[i], expected_regs[i][instr_count]);
                    error_count = error_count + 1;
                end
            end

            // Inline highlighting messages
            if(stall)
                $display("\033[33m*** Stall at instr #%0d, PC=%h ***\033[0m", instr_count, PC);
            if(forwardA || forwardB)
                $display("\033[32m*** Forwarding triggered at instr #%0d: FwdA=%b FwdB=%b, PC=%h ***\033[0m",
                         instr_count, forwardA, forwardB, PC);
        end
    end

endmodule