class alu_driver;

    mailbox #(alu_transaction) gen2drv;
    virtual alu_if vif;

    function new(mailbox #(alu_transaction) mb, virtual alu_if intf);
        this.gen2drv = mb;
        this.vif     = intf;
    endfunction

    task run();
        alu_transaction tx;
        forever begin
            gen2drv.get(tx);
            @(vif.drv_cb);
            vif.drv_cb.A         <= tx.A;
            vif.drv_cb.B         <= tx.B;
            vif.drv_cb.opcode    <= tx.opcode;
            vif.drv_cb.shift_amt <= tx.shift_amt;
            #2;
            ->vif.drv_done;
        end
    endtask

endclass

