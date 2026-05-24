class alu_generator;

    mailbox #(alu_transaction) gen2drv;
    mailbox #(alu_transaction) gen2scb;

    function new(mailbox #(alu_transaction) drv_mb,
                 mailbox #(alu_transaction) scb_mb);
        this.gen2drv = drv_mb;
        this.gen2scb = scb_mb;
    endfunction

    task send(alu_transaction tx);
        gen2drv.put(tx);
        gen2scb.put(tx);
    endtask

endclass

