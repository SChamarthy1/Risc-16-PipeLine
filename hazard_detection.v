// Module Name : hazard_detection
// Project     : RISC-16 Processor with Forwarding and Hazard Detection
// Description :
// This module detects data hazards that cannot be resolved by forwarding.
// Specifically, it handles the Load-Use hazard.
//
// A Load-Use hazard occurs when:
//   - The instruction in the EX stage is a LOAD instruction
//   - The next instruction (in the ID stage) needs the loaded data
//
// Since the data from a LOAD instruction is only available after the MEM
// stage, the pipeline must be stalled for one cycle.
//
// The hazard detection unit stalls the pipeline by:
//   - Preventing the PC from updating
//   - Freezing the IF/ID pipeline register
//
// Inputs:
// id_ex_memread - Indicates whether the instruction in EX stage is a LOAD
// id_ex_rd      - Destination register of the instruction in EX stage
// if_id_rs1     - Source register 1 of instruction in ID stage
// if_id_rs2     - Source register 2 of instruction in ID stage
//
// Outputs:
// pc_write      - Controls whether the PC can update
// if_id_write   - Controls writing into IF/ID pipeline register
//
// Behavior:
// If a Load-Use hazard is detected:
//   pc_write = 0  → PC does not update (stall fetch stage)
//   if_id_write = 0 → IF/ID register holds its value
// -----------------------------------------------------------------------------

module hazard_detection(

    input  wire        id_ex_memread,   // Indicates if EX stage instruction is a LOAD
    input  wire [3:0]  id_ex_rd,        // Destination register in EX stage
    input  wire [3:0]  if_id_rs1,       // Source register 1 of instruction in ID stage
    input  wire [3:0]  if_id_rs2,       // Source register 2 of instruction in ID stage

    output reg         pc_write,        // Control signal to allow/disallow PC update
    output reg         if_id_write      // Control signal for IF/ID pipeline register
);

    // -------------------------------------------------------------------------
    // Combinational Logic for Hazard Detection
    // -------------------------------------------------------------------------
    always @(*) begin

        // Default condition: No hazard
        // Allow pipeline to operate normally
        pc_write    = 1'b1;
        if_id_write = 1'b1;

        // ---------------------------------------------------------------------
        // Load-Use Hazard Detection
        // ---------------------------------------------------------------------
        // If the instruction in EX stage is a LOAD instruction and
        // its destination register matches either source register
        // of the instruction currently in ID stage, a stall is required.
        // ---------------------------------------------------------------------
        if (id_ex_memread &&
           ((id_ex_rd == if_id_rs1) ||
            (id_ex_rd == if_id_rs2))) begin

            // Stall the PC so that the fetch stage does not move forward
            pc_write = 1'b0;

            // Freeze the IF/ID pipeline register
            // This effectively inserts a bubble (NOP) in the pipeline
            if_id_write = 1'b0;
        end

    end

endmodule