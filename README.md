# CA1 — Leaky Integrate-and-Fire (LIF) Neuron

Computer Architecture assignment (`CA1`) implementing a digital **Leaky Integrate-and-Fire (LIF) neuron** in Verilog, verified with a testbench and visualized using Python.

## Project Contents

* **Hardware Design (Verilog):**

  * `lif_neuron.v` — Top-level LIF neuron module.

  * `datapath.v` & `controller.v` — Separation of datapath arithmetic/state and control logic.

  * `alu.v` & `building_blocks.v` — Arithmetic and foundational digital building blocks.

* **Verification & Test Data:**

  * `tb_lif_neuron.v` — Verilog testbench driving simulation stimuli and observing neuron behavior.

  * `Test_New.csv` & `weights.mif` — Input test vectors and memory initialization weights.

* **Analysis & Documentation:**

  * `plot.py` — Python script for plotting/analyzing simulation outputs (`Figure_1.png`).

  * `Drawing.jpeg` — Hand-drawn datapath and controller diagram on paper.

  * `CA#01.pdf` — Project specification defining the assignment requirements.

## Simulation

1. **Simulate the Verilog design:** Compile `lif_neuron.v`, `datapath.v`, `controller.v`, `alu.v`, `building_blocks.v`, and `tb_lif_neuron.v` with your Verilog simulator (such as `iverilog` or ModelSim) and run the simulation to generate output logs/data.