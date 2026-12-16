# Comparative Study of Multipliers

A Verilog and SystemVerilog study of three combinational multiplier architectures: **array**, **compressor tree**, and **radix-4 Booth**. The designs show how the same multiplication operation can be built with cascaded row adders, column compression, or Booth recoding.

![Architecture comparison of the array, compressor-tree, and radix-4 Booth multipliers](assets/multiplier-architecture-comparison%20%281%29.png)

## Designs

| Architecture | Operands | How it forms the product |
| --- | --- | --- |
| [Parameterized array](rtl/array) | Unsigned, `N × N` | Generates AND-based partial products and adds shifted rows in sequence. The 4-bit configuration uses three row-adder stages. |
| [Compressor tree](rtl/compressor_tree) | Unsigned, 4 × 4 | Uses six full adders to compress the partial products into two rows, then adds those rows. |
| [Radix-4 Booth](rtl/booth) | Signed, 4 × 4 and 8 × 8 | Recodes overlapping three-bit windows into digits from −2 to +2. The 4-bit design generates two rows and the 8-bit design generates four. |

[Shared RTL](rtl/common) · [Standalone compressor cells](rtl/compressors) · [Testbenches](tb)

## Simulate in Vivado

1. Add the RTL for one design and its shared dependencies from `rtl/common` as **Design Sources**. Use SystemVerilog for the compressor tree.
2. Add the corresponding testbench from `tb` as a **Simulation Source** and set it as the simulation top.
3. Run **Behavioral Simulation**. Interpret the array and compressor-tree products as unsigned and the Booth products as signed two’s complement.

For example, `4'hF × 4'hF` is `8'hE1` (225) for the unsigned designs and `8'h01` (1) for signed Booth.

## FPGA comparison
Comming sooon
<!-- This line is hidden in the rendered README. -->

<!--
TODO: Add Vivado utilization and timing results
after running all the multiplier designs.
-->The chart summarizes RTL structure. FPGA utilization and post-route delay are pending. For each run, record the FPGA part, operand width, signedness, LUT and DSP counts, and input-to-output data path delay. For a like-for-like benchmark, match operand width and signedness as well as the FPGA target and synthesis settings.
