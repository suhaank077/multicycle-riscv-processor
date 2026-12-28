module alu (
    input  logic [31:0] operand_a_i,
    input  logic [31:0] operand_b_i,
    input  cpu_pkg::instr_type_e instr_type_i,
    output logic [31:0] result_o
);

    import cpu_pkg::*;

    always_comb begin
        case (instr_type_i)

            ADD, ADDI, LOAD, STORE: begin
                result_o = operand_a_i + operand_b_i;
            end

            SUB, BEQ: begin
                result_o = operand_a_i - operand_b_i;
            end

            SLL: begin
                result_o = operand_a_i << operand_b_i[4:0];
            end

            SRL: begin
                result_o = operand_a_i >> operand_b_i[4:0];
            end

            default: result_o = 32'b0;

        endcase
    end

endmodule