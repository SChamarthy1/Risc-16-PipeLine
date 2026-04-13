module risc16_top (
    input  wire clk,
    input  wire reset
);

    // ======================================================
    // ------------------- FETCH STAGE ----------------------
    // ======================================================

    wire [15:0] pc_out;
    wire [15:0] pc_next;
    wire pc_enable;

    assign pc_next = pc_out + 16'd2;

    pc program_counter (
        .clk(clk),
        .reset(reset),
        .pc_write(pc_enable),
        .pc_in(pc_next),
        .pc_out(pc_out)
    );

    wire [15:0] instruction;

    instruction_memory instr_mem (
        .addr(pc_out),
        .instr(instruction)
    );



    // ======================================================
    // ------------------ IF / ID PIPE ----------------------
    // ======================================================

    wire [15:0] id_instr;
    wire [15:0] id_pc;
    wire ifid_enable;

    if_id if_id_reg (
        .clk(clk),
        .reset(reset),
        .write_en(ifid_enable),
        .instr_in(instruction),//INSTRUCTION FROM INSTRUCTION MEMORY
        .pc_in(pc_out),
        .instr_out(id_instr),
        .pc_out(id_pc)
    );



    // ======================================================
    // ------------------ DECODE STAGE ----------------------
    // ======================================================

    wire [3:0] opcode = id_instr[15:12];
    wire [3:0] rs1    = id_instr[11:8];
    wire [3:0] rs2    = id_instr[7:4];
    wire [3:0] rd     = id_instr[3:0];



    // Control signals

    wire ctrl_regwrite;
    wire ctrl_memread;
    wire ctrl_memwrite;
    wire ctrl_memtoreg;
    wire [2:0] ctrl_aluop;

    control_unit CU (
        .opcode(opcode),
        .reg_write(ctrl_regwrite),
        .mem_read(ctrl_memread),
        .mem_write(ctrl_memwrite),
        .mem_to_reg(ctrl_memtoreg),
        .alu_op(ctrl_aluop)
    );



    // ======================================================
    // ---------------- REGISTER FILE -----------------------
    // ======================================================

    wire [15:0] reg_data1;
    wire [15:0] reg_data2;

    wire [15:0] wb_data;
    wire wb_regwrite;
    wire [3:0] wb_rd;

    reg_file RF (
        .clk(clk),
        .we(wb_regwrite),
        .rs1(rs1),
        .rs2(rs2),
        .rd(wb_rd),
        .wd(wb_data),
        .rd1(reg_data1),
        .rd2(reg_data2)
    );



    // ======================================================
    // ---------------- HAZARD DETECTION --------------------
    // ======================================================

    wire ex_memread;
    wire [3:0] idex_rd;

    hazard_detection HDU (
        .id_ex_memread(ex_memread),
        .id_ex_rd(idex_rd),
        .if_id_rs1(rs1),
        .if_id_rs2(rs2),
        .pc_write(pc_enable),
        .if_id_write(ifid_enable)
    );



    // Stall condition

    wire stall_condition;

    assign stall_condition =
        ex_memread &&
        ((idex_rd == rs1) || (idex_rd == rs2));



    // Bubble insertion

    wire id_regwrite  = stall_condition ? 1'b0 : ctrl_regwrite;
    wire id_memread   = stall_condition ? 1'b0 : ctrl_memread;
    wire id_memwrite  = stall_condition ? 1'b0 : ctrl_memwrite;
    wire id_memtoreg  = stall_condition ? 1'b0 : ctrl_memtoreg;
    wire [2:0] id_aluop = stall_condition ? 3'b000 : ctrl_aluop;



    // ======================================================
    // ------------------ ID / EX PIPE ----------------------
    // ======================================================

    wire ex_regwrite;
    wire ex_memwrite;
    wire ex_memtoreg;
    wire [2:0] ex_aluop;

    wire [15:0] ex_rd1;
    wire [15:0] ex_rd2;

    wire [3:0] ex_rs1;
    wire [3:0] ex_rs2;

    wire [15:0] ex_pc;
    wire [15:0] ex_imm;

    id_ex id_ex_reg (

        .clk(clk),
        .reset(reset),

        .reg_write_in(id_regwrite),
        .mem_read_in(id_memread),
        .mem_write_in(id_memwrite),
        .mem_to_reg_in(id_memtoreg),
        .alu_ctrl_in(id_aluop),

        .pc_in(id_pc),
        .rd1_in(reg_data1),
        .rd2_in(reg_data2),
        .imm_in(16'd0),
        .rs1_in(rs1),
        .rs2_in(rs2),
        .rd_in(rd),

        .reg_write(ex_regwrite),
        .mem_read(ex_memread),
        .mem_write(ex_memwrite),
        .mem_to_reg(ex_memtoreg),
        .alu_ctrl(ex_aluop),

        .pc(ex_pc),
        .rd1(ex_rd1),
        .rd2(ex_rd2),
        .imm(ex_imm),
        .rs1(ex_rs1),
        .rs2(ex_rs2),
        .rd(idex_rd)
    );



    // ======================================================
    // ------------------ EXECUTE STAGE ---------------------
    // ======================================================

    wire [1:0] forwardA;
    wire [1:0] forwardB;

    wire [15:0] alu_inputA;
    wire [15:0] alu_inputB;
    wire [15:0] alu_result;

    wire mem_regwrite;
    wire [3:0] mem_rd;
    wire [15:0] mem_alu_res;

    forwarding_unit FU (
        .ex_mem_regwrite(mem_regwrite),
        .mem_wb_regwrite(wb_regwrite),
        .ex_mem_rd(mem_rd),
        .mem_wb_rd(wb_rd),
        .id_ex_rs1(ex_rs1),
        .id_ex_rs2(ex_rs2),
        .forwardA(forwardA),
        .forwardB(forwardB)
    );



    assign alu_inputA =
        (forwardA == 2'b10) ? mem_alu_res :
        (forwardA == 2'b01) ? wb_data :
                              ex_rd1;

    assign alu_inputB =
        (forwardB == 2'b10) ? mem_alu_res :
        (forwardB == 2'b01) ? wb_data :
                              ex_rd2;



    alu ALU (
        .a(alu_inputA),
        .b(alu_inputB),
        .alu_ctrl(ex_aluop),
        .result(alu_result)
    );



    // ======================================================
    // ------------------ EX / MEM PIPE ---------------------
    // ======================================================

    wire mem_memread;
    wire mem_memwrite;
    wire mem_memtoreg;
    wire [15:0] mem_rd2;

    ex_mem ex_mem_reg (

        .clk(clk),
        .reset(reset),

        .reg_write_in(ex_regwrite),
        .mem_read_in(ex_memread),
        .mem_write_in(ex_memwrite),
        .mem_to_reg_in(ex_memtoreg),
        .alu_res_in(alu_result),
        .rd2_in(ex_rd2),
        .rd_in(idex_rd),

        .reg_write(mem_regwrite),
        .mem_read(mem_memread),
        .mem_write(mem_memwrite),
        .mem_to_reg(mem_memtoreg),
        .alu_res(mem_alu_res),
        .rd2(mem_rd2),
        .rd(mem_rd)
    );



    // ======================================================
    // ------------------ MEMORY STAGE ----------------------
    // ======================================================

    wire [15:0] mem_read_data;

    data_mem data_memory (
        .clk(clk),
        .mem_read(mem_memread),
        .mem_write(mem_memwrite),
        .addr(mem_alu_res),
        .wd(mem_rd2),
        .rd(mem_read_data)
    );



    // ======================================================
    // ------------------ MEM / WB PIPE ---------------------
    // ======================================================

    wire wb_memtoreg;
    wire [15:0] wb_alu_res;
    wire [15:0] wb_mem_data;

    mem_wb mem_wb_reg (

        .clk(clk),
        .reset(reset),

        .reg_write_in(mem_regwrite),
        .mem_to_reg_in(mem_memtoreg),
        .alu_res_in(mem_alu_res),
        .mem_data_in(mem_read_data),
        .rd_in(mem_rd),

        .reg_write(wb_regwrite),
        .mem_to_reg(wb_memtoreg),
        .alu_res(wb_alu_res),
        .mem_data(wb_mem_data),
        .rd(wb_rd)
    );



    // ======================================================
    // ------------------ WRITE BACK ------------------------
    // ======================================================

    assign wb_data = wb_memtoreg ? wb_mem_data : wb_alu_res;

endmodule