module imm_gen(input logic [31:0] instr_i, input cpu_pkg::instr_type_e instr_type_i, output logic [31:0] imm_o);
    import cpu_pkg::*;
    always_comb begin
        case (instr_type_i) 
            ADDI, LOAD: begin  
                imm_o = {{20{instr_i[31]}}, instr_i[31:20]};
            end
            STORE: begin
                imm_o = {{20{instr_i[31]}}, instr_i[31:25], instr_i[11:7]};
            end
            BEQ: begin
                imm_o = {{19{instr_i[31]}}, instr_i[31], instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
            end

            default: imm_o = 32'b0;
        endcase

    end

endmodule