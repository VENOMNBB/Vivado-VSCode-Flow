# Example: uvm_counter (SystemVerilog + UVM)

A 4-bit synchronous counter with reset and enable, verified by a minimal
single-file UVM testbench. It is a copy of `templates/systemverilog-uvm/` with
two files added:

| File | Purpose |
|------|---------|
| `src/counter.sv` | RTL: `always_ff` counter, synchronous `rst`, `en` |
| `sim/counter_tb.sv` | Interface, UVM package (item, sequence, driver, monitor, scoreboard with reference model, agent, env, test) and the `counter_tb` top module |

## Run

Open this folder in VS Code, then:

```powershell
make sim UVM=1                              # run counter_test
make simwave UVM=1                          # run, then open wave.vcd
make sim UVM=1 UVM_VERBOSITY=UVM_HIGH       # print every scoreboard check
make sim UVM=1 UVM_TEST=counter_test        # pick a test by name (+UVM_TESTNAME)
make schematic                              # RTL schematic of counter
```

Expected output near the end:

```
UVM_INFO ... [SB] *** TEST PASSED: 51 checks ***
--- UVM Report Summary ---
UVM_ERROR :    0
UVM_FATAL :    0
```

## How the bench is laid out

```
counter_tb (module)
 ├─ clk generator (100 MHz)
 ├─ counter_if vif
 ├─ counter dut
 └─ run_test("counter_test")
      └─ counter_env
           ├─ counter_agent
           │    ├─ uvm_sequencer #(counter_item)
           │    ├─ counter_driver   (drives rst/en on negedge)
           │    └─ counter_monitor  (samples on posedge, writes to ap)
           └─ counter_scoreboard     (reference model, PASS/FAIL count)
```

Everything is in one file so the Makefile's auto-detection keeps working.
When the bench grows, see [docs/UVM.md](../../docs/UVM.md) for how to split the
classes into `.svh` files and set `TOP` explicitly.
