module control_unit(
    input  wire [3:0] opcode,     // instruction opcode

    output reg        reg_write,  // register write enable
    output reg        mem_read,   // memory read enable
    output reg        mem_write,  // memory write enable
    output reg        mem_to_reg, // select memory data for WB
    output reg  [2:0] alu_op      // ALU operation select
);

    always @(*) begin
        // --------------------------------------------------
        // Default values (prevents latch inference)
        // --------------------------------------------------
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        alu_op     = 3'b000;

        // --------------------------------------------------
        // Opcode Decoding
        // --------------------------------------------------
        case (opcode)

            // -------- Arithmetic & Logic Instructions -------
            4'b0000: begin  // ADD
                reg_write = 1'b1;
                alu_op    = 3'b000;
            end

            4'b0001: begin  // SUB
                reg_write = 1'b1;
                alu_op    = 3'b001;
            end

            4'b0010: begin  // AND
                reg_write = 1'b1;
                alu_op    = 3'b010;
            end

            4'b0011: begin  // OR
                reg_write = 1'b1;
                alu_op    = 3'b011;
            end

            4'b0100: begin  // XOR
                reg_write = 1'b1;
                alu_op    = 3'b100;
            end

            4'b0101: begin  // MUL
                reg_write = 1'b1;
                alu_op    = 3'b101;
            end

            4'b0110: begin  // DIV
                reg_write = 1'b1;
                alu_op    = 3'b110;
            end

            // ---------------- Memory Instructions -----------
            4'b1000: begin  // LOAD
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;   // Write memory data to register
                alu_op     = 3'b000; // Address calculation using ADD
            end

            4'b1001: begin  // STORE
                mem_write = 1'b1;
                alu_op    = 3'b000;  // Address calculation using ADD
            end

            // ---------------- Default Case -------------------
            default: begin
                // No operation (safe state)
            end

        endcase
    end

endmodule
