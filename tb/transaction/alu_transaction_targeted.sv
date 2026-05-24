class alu_transaction_targeted extends alu_transaction;

    logic [3:0] target_opcode;

    constraint c_opcode_targeted {
        opcode == target_opcode;
    }

    function new(logic [3:0] op);
        target_opcode = op;
    endfunction

endclass

