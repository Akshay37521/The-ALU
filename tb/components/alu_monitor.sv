class alu_monitor;

    mailbox #(alu_transaction) mon2scb;
    virtual alu_if vif;
    bit active;

    function new(mailbox #(alu_transaction) mb, virtual alu_if intf);
        this.mon2scb = mb;
        this.vif     = intf;
        this.active  = 0;
    endfunction

    task run();
        alu_transaction tx;
        forever begin
            @(vif.drv_done);
            if (!active) continue;
            tx          = new();
            tx.result   = vif.result;
            tx.zero     = vif.zero;
            tx.carry    = vif.carry;
            tx.overflow = vif.overflow;
            tx.negative = vif.negative;
            mon2scb.put(tx);
        end
    endtask

endclass

