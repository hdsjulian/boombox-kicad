# Boombox: ESP32-S3 speaker board

A 65 × 65 mm, 4-layer stereo amplifier board built around an ESP32-S3, designed in **KiCad 10** for assembly at JLCPCB.
It's made for battery-powered outdoor speakers (a 1S Li-ion pack, for example 16 × 18650 in parallel) and also runs from USB-C PD.

**Status (December 2026):** the schematic and layout are finished and pass the electrical and design-rule checks
(ERC 0, DRC 0 errors, fully routed). Revision 4 (12 December 2026) works in the findings of an outside hardware review.
**No board has been built or tested yet.**

**[The forest speaker, part by part](https://hdsjulian.github.io/boombox-kicad/)**: an illustrated explainer of the whole speaker this board goes into (exploded view, the sealed box, sync in the forest, four days on battery).

**[The speaker board, part by part](https://hdsjulian.github.io/boombox-kicad/board/)**: the board's real 3D model, with each main component lifted out and explained on its own, a 3D explorer and a searchable table of all 216 parts.

![3D render, top and underside](B/layout-3d.png)

## What's on the board
- **ESP32-S3-WROOM-1** module, microSD slot (4-bit), USB-C straight to the ESP32 for programming.
- **Audio:** PCM5102A I2S DAC → TS5A22362 input switch (DAC or external line input) → TPA3118D2 class-D amp, stereo, about 17 W per channel into 4 Ω (limited by the amp's PLIMIT setting so every supply gives the same loudness).
- **Battery:** 1S pack on an XT30 connector, P-MOSFET battery switch driven by an outside panel switch (cuts the pack for transport), TPS61288 boost to 12.36 V for the amp. No charger on the board, and no cell protection: the board relies on the pack's own protection board (BMS) and per-cell fuses.
- **USB-C:** CH224Q PD trigger asks for 15 V, TPS259474L eFuse with soft start and over-voltage cut-off. The cut-off sits somewhere between 18.6 and 19.9 V, so it is not a guaranteed block for a 20 V supply: the real protection is that the firmware never asks for 20 V.
- **Logic power:** LM66200 picks the higher of battery and USB 5 V, TPS63020 makes 3.3 V.
- **Sensing:** battery voltage divider, amp-rail (VSYS) divider on IO7 (also shows a tripped eFuse), board NTC and an input for a pack NTC.
- **UI:** reset, boot and three spare buttons, a slide switch, status LED, pads for an outside power switch / LED / reset.
- Optional headers (not fitted): programming/UART, a remote USB-C port, and two 1×7 shield headers.
- **J8 and J9 are either/or:** the on-board USB-C socket (J8) and the remote USB-C pads (J9) are wired in parallel. Use one or the other, never both at once; in remote-port builds, leave J8 off the board.

## Folders
| Path | What it is |
|---|---|
| `B/B.kicad_pro` | The KiCad project. Open this in KiCad 10. |
| `B/*.kicad_sch` | Schematic: root sheet plus power, audio, mcu, storage and ui sheets. |
| `B/B.kicad_pcb` | The board. |
| `B/library/` | Project symbol and footprint libraries, with 3D models. KiCad finds them automatically (paths are relative to the project). |
| `B/production/` | Files for JLCPCB: Gerber/drill zip, BOM, placement file, assembly drawings, rotation checklist. |
| `B/*.png` | Pictures of the layout. `layout-rev4.png` shows the revision 4 changes; the others show revision 3, and `layout-amp-area.png` / `layout-boost-area.png` are older close-ups. |
| `project-status.md` | Detailed design notes: circuit, pin map, firmware notes, decisions log, open items. |
| `chassis-brief.md` | Board size, heights, holes and connector positions for designing the enclosure. |

## Ordering at JLCPCB
1. PCB: upload `B/production/B-gerbers-JLC.zip` (4 layers, 1.6 mm).
2. Assembly: parts sit on **both sides**. Upload `BOM-JLC.csv` and `CPL-JLC.csv`.
3. In the PCB options, set **Via covering: Epoxy Filled & Capped**. 110 vias sit in or touch soldered pads (via-in-pad); unfilled, they would suck solder away from the joints. It costs extra on 4-layer boards; the price shows in the order form.
4. In JLC's placement preview, check the rotation of each part listed in `needs_check.txt`.
5. J1, J2, J7 and J10 are through-hole connectors: order them with JLC's through-hole assembly, or remove them from the BOM and solder them by hand.

## Firmware notes (short version)
- IO17 **BOOST_ON** must be driven high to play on battery (the boost is off by default).
- Never ask the CH224Q for 20 V; 9, 12 and 15 V are fine.
- IO7 reads the amp rail: VSYS = ADC voltage × 7.67. Near 0 V with USB plugged in means the eFuse has tripped.
- IO21 high keeps the amp shut down. IO41 (I2S MCLK) is unused while jumper JP1 grounds the DAC's SCK pin (the DAC then makes its clock from BCK).
- More in `project-status.md` (ESP32 pin map and "Firmware-relevant notes").

## Credits
Footprints, symbols and 3D models in `B/library/` for the JLC parts were generated from JLC/EasyEDA's parts library with JLC2KiCadLib.
Standard parts use KiCad's own libraries.
