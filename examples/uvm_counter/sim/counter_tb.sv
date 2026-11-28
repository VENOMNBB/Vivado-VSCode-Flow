// counter_tb.sv -- minimal, single-file UVM testbench for counter.sv
//
// Run:   make sim UVM=1
//        make simwave UVM=1            (sim + open wave.vcd)
//        make sim UVM=1 UVM_VERBOSITY=UVM_HIGH
//
// Everything (interface, package with all UVM classes, top module) lives in
// this one file so the Makefile's auto-detection (exactly one file in sim/)
// keeps working. For bigger benches, split the classes into *.svh files and
// `include them inside the package -- see docs/UVM.md (Layout A).
`timescale 1ns / 1ps

`include "uvm_macros.svh"

// ---------------------------------------------------------------------------
// Interface
// ---------------------------------------------------------------------------
interface counter_if (input logic clk);
    logic       rst;
    logic       en;
    logic [3:0] count;
endinterface

// ---------------------------------------------------------------------------
// UVM package
// ---------------------------------------------------------------------------
package counter_pkg;
    import uvm_pkg::*;

    // ---------------- sequence item ----------------
    class counter_item extends uvm_sequence_item;
        rand bit   rst;
        rand bit   en;
        logic [3:0] count;   // filled in by the monitor

        constraint c_rst { rst dist { 1 := 1, 0 := 19 }; }

        `uvm_object_utils_begin(counter_item)
            `uvm_field_int(rst,   UVM_ALL_ON)
            `uvm_field_int(en,    UVM_ALL_ON)
            `uvm_field_int(count, UVM_ALL_ON)
        `uvm_object_utils_end

        function new(string name = "counter_item");
            super.new(name);
        endfunction
    endclass

    // ---------------- sequence ----------------
    class counter_seq extends uvm_sequence #(counter_item);
        `uvm_object_utils(counter_seq)

        int unsigned n_items = 50;

        function new(string name = "counter_seq");
            super.new(name);
        endfunction

        task body();
            counter_item it;
            // Start with one reset cycle so the model is in a known state
            it = counter_item::type_id::create("rst_item");
            start_item(it);
            if (!it.randomize() with { rst == 1; }) `uvm_error("SEQ", "randomize failed")
            finish_item(it);

            repeat (n_items) begin
                it = counter_item::type_id::create("it");
                start_item(it);
                if (!it.randomize()) `uvm_error("SEQ", "randomize failed")
                finish_item(it);
            end
        endtask
    endclass

    // ---------------- driver ----------------
    class counter_driver extends uvm_driver #(counter_item);
        `uvm_component_utils(counter_driver)

        virtual counter_if vif;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual counter_if)::get(this, "", "vif", vif))
                `uvm_fatal("NOVIF", "virtual interface not set for driver")
        endfunction

        task run_phase(uvm_phase phase);
            forever begin
                seq_item_port.get_next_item(req);
                @(negedge vif.clk);          // drive away from the active edge
                vif.rst <= req.rst;
                vif.en  <= req.en;
                seq_item_port.item_done();
            end
        endtask
    endclass

    // ---------------- monitor ----------------
    class counter_monitor extends uvm_monitor;
        `uvm_component_utils(counter_monitor)

        virtual counter_if                vif;
        uvm_analysis_port #(counter_item) ap;

        function new(string name, uvm_component parent);
            super.new(name, parent);
            ap = new("ap", this);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual counter_if)::get(this, "", "vif", vif))
                `uvm_fatal("NOVIF", "virtual interface not set for monitor")
        endfunction

        task run_phase(uvm_phase phase);
            counter_item it;
            forever begin
                @(posedge vif.clk);
                it     = counter_item::type_id::create("mon_it");
                it.rst = vif.rst;             // inputs as seen by the DUT at this edge
                it.en  = vif.en;
                #1;                           // let the DUT output settle
                it.count = vif.count;
                ap.write(it);
            end
        endtask
    endclass

    // ---------------- scoreboard ----------------
    class counter_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(counter_scoreboard)

        uvm_analysis_imp #(counter_item, counter_scoreboard) imp;

        bit [3:0] expected;
        bit       synced = 0;   // becomes 1 after the first reset is observed
        int       n_pass = 0;
        int       n_fail = 0;

        function new(string name, uvm_component parent);
            super.new(name, parent);
            imp = new("imp", this);
        endfunction

        function void write(counter_item it);
            // Reference model
            if (it.rst)     begin expected = 4'd0; synced = 1; end
            else if (it.en) expected = expected + 4'd1;

            if (!synced) return;

            if (it.count === expected) begin
                n_pass++;
                `uvm_info("SB", $sformatf("PASS rst=%0b en=%0b count=%0d",
                          it.rst, it.en, it.count), UVM_HIGH)
            end else begin
                n_fail++;
                `uvm_error("SB", $sformatf("FAIL rst=%0b en=%0b count=%0d expected=%0d",
                           it.rst, it.en, it.count, expected))
            end
        endfunction

        function void report_phase(uvm_phase phase);
            if (n_fail == 0 && n_pass > 0)
                `uvm_info("SB", $sformatf("*** TEST PASSED: %0d checks ***", n_pass), UVM_NONE)
            else
                `uvm_error("SB", $sformatf("*** TEST FAILED: %0d pass, %0d fail ***", n_pass, n_fail))
        endfunction
    endclass

    // ---------------- agent ----------------
    class counter_agent extends uvm_agent;
        `uvm_component_utils(counter_agent)

        uvm_sequencer #(counter_item) sqr;
        counter_driver                drv;
        counter_monitor               mon;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sqr = uvm_sequencer#(counter_item)::type_id::create("sqr", this);
            drv = counter_driver::type_id::create("drv", this);
            mon = counter_monitor::type_id::create("mon", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            drv.seq_item_port.connect(sqr.seq_item_export);
        endfunction
    endclass

    // ---------------- env ----------------
    class counter_env extends uvm_env;
        `uvm_component_utils(counter_env)

        counter_agent      agt;
        counter_scoreboard sb;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = counter_agent::type_id::create("agt", this);
            sb  = counter_scoreboard::type_id::create("sb", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            agt.mon.ap.connect(sb.imp);
        endfunction
    endclass

    // ---------------- test ----------------
    class counter_test extends uvm_test;
        `uvm_component_utils(counter_test)

        counter_env env;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            env = counter_env::type_id::create("env", this);
        endfunction

        task run_phase(uvm_phase phase);
            counter_seq seq = counter_seq::type_id::create("seq");
            phase.raise_objection(this);
            seq.start(env.agt.sqr);
            repeat (3) @(posedge env.agt.drv.vif.clk);   // drain last transaction
            phase.drop_objection(this);
        endtask
    endclass

endpackage

// ---------------------------------------------------------------------------
// Top module (TOP = counter_tb, auto-detected from the file name)
// ---------------------------------------------------------------------------
module counter_tb;
    import uvm_pkg::*;
    import counter_pkg::*;

    logic clk = 0;
    always #5 clk = ~clk;   // 100 MHz

    counter_if vif (clk);

    counter dut (
        .clk  (clk),
        .rst  (vif.rst),
        .en   (vif.en),
        .count(vif.count)
    );

    initial begin
        vif.rst = 1'b1;
        vif.en  = 1'b0;
    end

    // Waveform dump -- opened by `make wave`
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, counter_tb);
    end

    initial begin
        uvm_config_db#(virtual counter_if)::set(null, "*", "vif", vif);
        run_test("counter_test");   // override with: make sim UVM=1 UVM_TEST=<name>
    end
endmodule
