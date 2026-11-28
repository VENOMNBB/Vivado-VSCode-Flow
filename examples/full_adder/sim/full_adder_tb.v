// full_adder_tb.v -- exhaustive self-checking testbench
// Run:  make simwave   (or Ctrl+Shift+B in VS Code)
`timescale 1ns / 1ps

module full_adder_tb;

    reg  a, b, cin;
    wire sum, cout;
    reg  [1:0] expected;

    integer i;
    integer errors = 0;

    full_adder dut (
        .a   (a),
        .b   (b),
        .cin (cin),
        .sum (sum),
        .cout(cout)
    );

    // Waveform dump -- opened by `make wave`
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, full_adder_tb);
    end

    initial begin
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            expected    = a + b + cin;
            #10;
            if ({cout, sum} !== expected) begin
                $display("FAIL: a=%b b=%b cin=%b -> sum=%b cout=%b (expected %b)",
                         a, b, cin, sum, cout, expected);
                errors = errors + 1;
            end else begin
                $display("PASS: a=%b b=%b cin=%b -> sum=%b cout=%b",
                         a, b, cin, sum, cout);
            end
        end

        if (errors == 0) $display("*** ALL 8 TESTS PASSED ***");
        else             $display("*** %0d TEST(S) FAILED ***", errors);
        $finish;
    end

endmodule
