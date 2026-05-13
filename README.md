# Ibex Demo System

![Ibex demo system block diagram](doc/IbexDemoSystemBlockDiagram.png "Ibex demo system block diagram with in the center an Ibex processor connected by a memory bus to the RAM, GPIO, SPI, UART and debug module. Switches, buttons and LEDs are connected to the GPIO. The LCD is driven by SPI. The UART is used for a serial console. Finally, the debug module is used to drive the JTAG.")

This is an example RISC-V SoC targeting the Arty-A7 FPGA board. It comprises the
[lowRISC Ibex core](https://www.github.com/lowrisc/ibex) along with the
following features:

* RISC-V debug support (using the [PULP RISC-V Debug Module](https://github.com/pulp-platform/riscv-dbg))
* UART
* GPIO
* PWM
* Timer
* SPI
* A basic peripheral to write ASCII output to a file and halt simulation from software

## Native Python Environment

```bash
git clone git@github.com:alvaruto/ibex-demo-system.git
cd ibex-demo-system
python3 -m venv .venv
source .venv/bin/activate
pip3 install -r python-requirements.txt
```

You may need to run the last command twice if you get the following error:
`ERROR: Failed building wheel for fusesoc`

## macOS Build Notes

The default software build expects a RISC-V bare-metal compiler with target C
library headers and libraries. On macOS, the Homebrew
`/opt/homebrew/bin/riscv64-elf-gcc` toolchain may be present but still fail with
missing target headers such as `stdlib.h` or `string.h`.

This checkout includes `sw/c/xpack_gcc_toolchain.cmake` for the xPack GNU
RISC-V Embedded GCC toolchain:

```text
~/Library/xPacks/@xpack-dev-tools/riscv-none-elf-gcc/15.2.0-1.1/.content
```

The xPack toolchain file selects `riscv-none-elf-gcc` and
`riscv-none-elf-objcopy`, uses the Ibex RV32IMC flags, and links `-lc -lgcc`
for newlib/libgcc support while the project uses `-nostdlib`.

Install the host tools used by the software and simulator flows:

```bash
brew install srecord libelf
```

`srecord` provides `srec_cat` for the `blank` software target. `libelf` is used
by the Verilator DPI memory utility.

## Building Software

### C stack

First the software must be built.
This can be passed to a verilator simulation model to be simulated on a PC.

```bash
mkdir -p sw/c/build
cd sw/c/build
cmake -DCMAKE_TOOLCHAIN_FILE=../xpack_gcc_toolchain.cmake ..
make
cd ../../..
```

Expected outputs include:

```text
sw/c/build/demo/hello_world/demo
sw/c/build/demo/lcd_st7735/lcd_st7735
sw/c/build/demo/simpleserial-aes/simpleserial-aes
sw/c/build/demo/basic-passwdcheck/basic-passwdcheck
sw/c/build/blank/blank.vmem
```

CMake caches the selected compiler in `sw/c/build/CMakeCache.txt` and
`sw/c/build/CMakeFiles/`. If the build directory was previously configured with
a different RISC-V compiler, clear the cache before reconfiguring:

```bash
cd sw/c/build
rm -rf CMakeCache.txt CMakeFiles
cmake -DCMAKE_TOOLCHAIN_FILE=../xpack_gcc_toolchain.cmake ..
make
cd ../../..
```

## Building Simulation

The Demo System simulator binary can be built via FuseSoC. From the Ibex
repository root run:

```bash
source .venv/bin/activate
fusesoc --cores-root=. run --target=sim --tool=verilator --setup --build lowrisc:ibex:demo_system
```

On macOS, `ibex_demo_system.core` passes Homebrew `libelf` include/library paths
to Verilator and adds `-Wno-fatal`. This lets Verilator 5.x continue past known
Ibex `UNOPTFLAT` warnings while still reporting them.

The expected simulator binary is:

```text
build/lowrisc_ibex_demo_system_0/sim-verilator/Vtop_verilator
```

## Running the Simulator

Having built the simulator and software, use the following commands to simulate
with Verilator. `<sw_elf_file>` should be a path to an ELF file  (or
alternatively a vmem file)
built as described above. Use `./sw/c/build/demo/hello_world/demo` to run the `demo`
binary.

Run from the repository root:
```bash
# For example :
./build/lowrisc_ibex_demo_system_0/sim-verilator/Vtop_verilator \
  --meminit=ram,./sw/c/build/demo/hello_world/demo

# Substitute <sw_elf_file> with a binary built above.
./build/lowrisc_ibex_demo_system_0/sim-verilator/Vtop_verilator [-t] --meminit=ram,<sw_elf_file>
```

Pass `-t` to get an FST trace of execution that can be viewed with
[GTKWave](http://gtkwave.sourceforge.net/).

The simulator prints the UART pseudo-terminal it creates and also writes UART
output to `uart0.log`. For the `hello_world` demo, the expected UART output is:

```text
I say hi using UART0!
```

If only C software changed, rebuild the software with `make` in `sw/c/build`
and rerun the existing simulator binary. If RTL, Ibex, FuseSoC core files, or
Verilator settings changed, rebuild the simulator with the FuseSoC command
above. The nonfatal warning below may appear during primitive generation:

```text
[Errno 2] No such file or directory: 'verible-verilog-syntax'
Verible parser failed, using regex fallback instead.
```

```
Simulation statistics
=====================
Executed cycles:  5899491
Wallclock time:   1.934 s
Simulation speed: 3.05041e+06 cycles/s (3050.41 kHz)

Performance Counters
====================
Cycles:                     457
NONE:                       0
Instructions Retired:       296
LSU Busy:                   108
Fetch Wait:                 20
Loads:                      53
Stores:                     55
Jumps:                      21
Conditional Branches:       12
Taken Conditional Branches: 7
Compressed Instructions:    164
Multiply Wait:              0
Divide Wait:                0
```
