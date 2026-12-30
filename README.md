# UART

A UART transmitter in Verilog with a self-checking testbench.

## Status
- [x] `uart_tx`: transmitter (8N1), parameterized baud divider
- [ ] `uart_rx`: receiver
- [ ] Random verification environment
- [ ] FPGA synthesis report

## Run
```
iverilog -g2012 -o sim rtl/uart_tx.v tb/tb_uart_tx.v && vvp sim
verilator --lint-only -Wall rtl/uart_tx.v
```
Expected: `PASS: all bytes OK`
