class alu_transaction_flag extends alu_transaction;

    rand bit hunt_zero;
    rand bit hunt_carry;
    rand bit hunt_overflow;
    rand bit hunt_negative;

    // At least one flag must be hunted
    constraint c_hunt_at_least_one {
        (hunt_zero | hunt_carry | hunt_overflow | hunt_negative) == 1'b1;
    }

    //hunt zero on ADD: B = -A so A+B = 0x00
    constraint c_zero_add {
        if (hunt_zero && opcode == 4'b0000)
            B == (~A + 8'h01);
    }

    // Hunt zero on SUB: A == B
    constraint c_zero_sub {
        if (hunt_zero && opcode == 4'b0001)
            B == A;
    }

    // Hunt zero on XOR: A == B
    constraint c_zero_xor {
        if (hunt_zero && opcode == 4'b0100)
            B == A;
    }

    // Hunt carry on ADD: force unsigned overflow (A+B > 0xFF)
    constraint c_carry_add {
        if (hunt_carry && opcode == 4'b0000) {
            A inside {[8'h80 : 8'hFF]};
            B inside {[8'h80 : 8'hFF]};
        }
    }

    // Hunt carry on SUB: A < B (borrow)
    constraint c_carry_sub {
        if (hunt_carry && opcode == 4'b0001)
            A < B;
    }

    // Hunt overflow on ADD: same sign inputs, upper half
    // 0x40+0x40=0x80 triggers signed overflow
    constraint c_overflow_add {
        if (hunt_overflow && opcode == 4'b0000) {
            A inside {[8'h40 : 8'h7F]};
            B inside {[8'h40 : 8'h7F]};
        }
    }

    // Hunt overflow on SUB: different sign, result flips
    constraint c_overflow_sub {
        if (hunt_overflow && opcode == 4'b0001) {
            A inside {[8'h80 : 8'hFF]};
            B inside {[8'h01 : 8'h7F]};
        }
    }

    // Hunt negative: result MSB must be 1
    // For ADD constrain A to upper half
    constraint c_negative_add {
        if (hunt_negative && opcode == 4'b0000)
            A inside {[8'h80 : 8'hFF]};
    }

    // For OR negative: at least one operand MSB=1
    constraint c_negative_or {
        if (hunt_negative && opcode == 4'b0011)
            A[7] == 1'b1;
    }

endclass

