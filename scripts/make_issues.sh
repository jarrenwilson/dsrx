#!/bin/bash
# Creates one milestone per phase and one issue per task on GitHub. Run once, after the first push.
set -e

ms() { gh api "repos/{owner}/{repo}/milestones" -f title="$1" -f due_on="$2T23:59:59Z" --silent; echo "milestone: $1"; }
is() { gh issue create --milestone "$1" --title "$2" --body "$3" > /dev/null; echo "  issue: $2"; }

D="v0.1 Digital blocks"
L="v0.2 FPGA loopback"
A="v0.3 Analog front end"
X="v1.0 Extension and write-up"
ms "$D" 2027-02-07
ms "$L" 2027-02-14
ms "$A" 2027-02-28
ms "$X" 2027-03-12

is "$D" "uart_tx"    "make test-uart_tx passes. Add to DONE. Paste a waveform screenshot."
is "$D" "nco"        "make test-nco passes, SFDR above 58 dBc. Derive the 6.02 dB per phase bit rule in docs/notes.md."
is "$D" "dsm_dac"    "make test-dsm_dac passes. Save the noise-shaping plot to docs/img."
is "$D" "iq_framer"  "make test-iq_framer passes with random back-pressure."
is "$D" "Board check: blinky on hardware" "make prog TOP=blinky. Photo or video in docs/img."
is "$D" "cic_decim"  "make test-cic_decim passes bit-exact. Derive register growth in docs/notes.md."
is "$D" "fir_decim"  "make test-fir_decim passes bit-exact with one multiplier."
is "$L" "mixer_1b and rx_chain" "Both tests pass. Save the spectrum."
is "$L" "dsrx_top" "make test-dsrx_top passes: SNR above 45 dB through the UART pin."
is "$L" "Hardware loopback" "Capture on the Mac, SNR close to simulation. Record LUT, FF, DSP and Fmax."
is "$A" "ngspice front end" "make spice passes. Sweep C and hysteresis, table in docs/notes.md."
is "$A" "dsm_adc_if and breadboard" "Test passes, then bit density follows a DC input on the bench."
is "$A" "Measure SNR, ENOB and SFDR" "Amplitude sweep from the headphone jack, plotted in docs/results.md."
is "$A" "AM demo" "Audio recovered from a 15 kHz AM carrier. Short clip or video."
is "$X" "Extension: sky130 comparator, Tiny Tapeout or PCB" "Pick one track from the plan and finish it."
is "$X" "Write-up and release" "README results table, block diagram, video, tag v1.0."
