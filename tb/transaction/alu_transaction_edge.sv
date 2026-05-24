class alu_transaction_edge extends alu_transaction;

    constraint c_a_edge {
        A dist {
            8'h00         := 20,
            8'hFF         := 20,
            8'h01         := 10,
            8'hFE         := 10,
            8'h7F         := 10,
            8'h80         := 10,
            [8'h02:8'h7E] := 10,
            [8'h81:8'hFD] := 10
        };
    }

    constraint c_b_edge {
        B dist {
            8'h00         := 20,
            8'hFF         := 20,
            8'h01         := 10,
            8'hFE         := 10,
            8'h7F         := 10,
            8'h80         := 10,
            [8'h02:8'h7E] := 10,
            [8'h81:8'hFD] := 10
        };
    }

endclass

