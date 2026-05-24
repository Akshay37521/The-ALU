class alu_transaction_same extends alu_transaction;

    constraint c_same_operand {
        B == A;
    }

endclass

