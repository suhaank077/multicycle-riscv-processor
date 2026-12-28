module control_unit (
    input logic clk_i,
    input logic rst_i,
    input logic en_i,

    input logic instr_vld_i,
    input cpu_pkg::instr_type_e instr_type_i,
    input logic dsram_rready_i,

    output logic stall_core_o,
    output logic rd_write_en_o,
    output logic mem_to_reg_o,
    output logic dsram_en_o,
    output logic dsram_write_en_o,
    output logic branch_vld_o,
    output logic halted_o
);

    import cpu_pkg::*;

    typedef enum logic [1:0] {
    FETCH,
    EXECUTE,
    LOAD_WAIT,
    HALTED
    } state_t;

    state_t state, next_state;

    always_ff @(posedge clk_i) begin
        if (rst_i)
            state <= FETCH;
        else if (en_i)
            state <= next_state;
    end

    always_comb begin
    next_state = state;

    case (state)

        FETCH: begin
            if (instr_vld_i) begin
                next_state = EXECUTE;
            end else begin
                next_state = FETCH;
            end
        end

        EXECUTE: begin
            if (instr_type_i == LOAD)
                next_state = LOAD_WAIT;
            else if (instr_type_i == EBREAK)
                next_state = HALTED;
            else
                next_state = FETCH;
        end

        LOAD_WAIT: begin
            if (dsram_rready_i) begin
                next_state = FETCH;
            end else begin
                next_state = LOAD_WAIT;
            end
        end

        HALTED: begin
            next_state = HALTED;
        end

        default: next_state = FETCH;

    endcase
    end


    always_comb begin
        stall_core_o      = 1'b1;
        rd_write_en_o     = 1'b0;
        mem_to_reg_o      = 1'b0;
        dsram_en_o        = 1'b0;
        dsram_write_en_o  = 1'b0;
        branch_vld_o      = 1'b0;
        halted_o          = (state == HALTED);

        if (en_i && !rst_i) begin
            case (state)
                FETCH: begin
                   //defaults
                end

                EXECUTE: begin
                    case (instr_type_i)
                        ADD, ADDI, SUB, SLL, SRL: begin
                            stall_core_o  = 1'b0;
                            rd_write_en_o = 1'b1;
                        end
                        LOAD: begin
                            dsram_en_o = 1'b1;
                        end
                        STORE: begin
                            stall_core_o  = 1'b0;
                            dsram_en_o = 1'b1;
                            dsram_write_en_o = 1'b1;
                        end

                        BEQ: begin
                            stall_core_o  = 1'b0;
                            branch_vld_o = 1'b1;
                        end

                        EBREAK: begin
                            //defaults
                        end

                        default: begin
                            stall_core_o = 1'b0;
                        end

                    endcase
                end

                LOAD_WAIT: begin
                    if (dsram_rready_i) begin
                        stall_core_o  = 1'b0;
                        rd_write_en_o = 1'b1;
                        mem_to_reg_o = 1'b1;

                    end
                end

                HALTED: begin
                    //nothing needed here
                end 

                default: begin
                    // Defaults
                end

            endcase

        end
    end

endmodule