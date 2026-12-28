
module decoder (
    input  logic [31:0] instr_i,
    output cpu_pkg::instr_type_e instr_type_o
);

    import cpu_pkg::*;

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instr_i[6:0];
    assign funct3 = instr_i[14:12];
    assign funct7 = instr_i[31:25];

    always_comb begin

        // Default instruction
        instr_type_o = NOP;

        case (opcode)

            // R-type: ADD, SUB, SLL, SRL
            7'b0110011: begin
                case (funct3)

                    3'b000: begin
                        case (funct7)
                            7'b0000000: instr_type_o = ADD;
                            7'b0100000: instr_type_o = SUB;
                            default:    instr_type_o = NOP;
                        endcase
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000)
                            instr_type_o = SLL;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            instr_type_o = SRL;
                    end

                    default: instr_type_o = NOP;

                endcase
            end

            // I-type: ADDI
            7'b0010011: begin
                case (funct3)
                    3'b000: instr_type_o = ADDI;
                    default: instr_type_o = NOP;
                endcase
            end

            // I-type: LOAD (LW)
            7'b0000011: begin
                case (funct3)
                    3'b010: instr_type_o = LOAD;
                    default: instr_type_o = NOP;
                endcase
            end

            // S-type: STORE (SW)
            7'b0100011: begin
                case (funct3)
                    3'b010: instr_type_o = STORE;
                    default: instr_type_o = NOP;
                endcase
            end

            // B-type: BEQ
            7'b1100011: begin
                case (funct3)
                    3'b000: instr_type_o = BEQ;
                    default: instr_type_o = NOP;
                endcase
            end

            // EBREAK
            7'b1110011: begin
                if (instr_i == 32'h00100073)
                    instr_type_o = EBREAK;
            end

            default: instr_type_o = NOP;

        endcase
    end

endmodule
