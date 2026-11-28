# Example: full_adder (Verilog)

A 1-bit full adder with an exhaustive, self-checking testbench. It is a copy of
`templates/verilog/` with two files added:

| File | Purpose |
|------|---------|
| `src/full_adder.v` | RTL: `sum = a ^ b ^ cin`, `cout = (a & b) \| (cin & (a ^ b))` |
| `sim/full_adder_tb.v` | Drives all 8 input combinations, compares against `a + b + cin`, dumps `wave.vcd` |

## Run

Open this folder in VS Code (**File → Open Folder…**), then in the terminal:

```powershell
make sim          # compile + elaborate + simulate in xsim
make simwave      # same, then open wave.vcd in Surfer / VaporView
make schematic    # RTL schematic of full_adder in Vivado
make clean
```

Or press **Ctrl+Shift+B** and pick a task.

Expected output (end of log):

```
PASS: a=1 b=1 cin=1 -> sum=1 cout=1
*** ALL 8 TESTS PASSED ***
```

`TOP` (`full_adder_tb`) and `RTL_TOP` (`full_adder`) are auto-detected because
`sim/` and `src/` each contain exactly one file whose name matches its module.
