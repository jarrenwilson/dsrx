# dsrx: delta-sigma digital-IF receiver

A small radio receiver back end on an FPGA. An RC network and one comparator turn an analog input into a 3.375 MS/s bit stream. The FPGA mixes that to baseband, filters it and streams I/Q samples to a computer.

```
analog in -> RC + comparator -> dsm_adc_if -> mixer_1b -> cic_decim /64 -> fir_decim /4 -> iq_framer -> uart_tx -> USB
                     ^               |            ^
                     +--- feedback --+           nco (LO)
```

Target: Sipeed Tang Nano 20K (Gowin GW2AR-18), 27 MHz, open-source tools.

## Status

- [x] strobe_gen
- [ ] uart_tx
- [ ] nco
- [ ] dsm_dac
- [ ] cic_decim
- [ ] fir_decim
- [ ] mixer_1b
- [ ] rx_chain
- [ ] iq_framer
- [ ] dsrx_top in loopback on hardware
- [ ] dsm_adc_if with the analog front end
- [ ] measured results

## Run it

```
pip install -r requirements.txt
make test              # every finished block
make test-nco          # one block
make bit TOP=blinky    # bitstream
make prog TOP=blinky   # load the board
```

Needs [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) on the PATH, plus ngspice for `make spice`.

## Layout

| Folder | Contents |
| --- | --- |
| `rtl/` | synthesizable SystemVerilog, one module per file |
| `tb/` | one testbench per module |
| `verify/` | Python stimulus and checks |
| `model/` | coefficient and ROM generation |
| `fpga/` | board top levels and pin constraints |
| `analog/` | ngspice decks, sky130 comparator, KiCad board |
| `host/` | capture, analysis and AM demodulation on the computer |
| `docs/` | design notes and measured results |

## Results

See [docs/results.md](docs/results.md).
