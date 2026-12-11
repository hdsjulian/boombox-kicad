# Boombox: ESP32-S3 speaker board

A 65 × 65 mm, 4-layer stereo amplifier board built around an ESP32-S3, designed in **KiCad 10** for assembly at JLCPCB.
It's made for battery-powered outdoor speakers (a 1S Li-ion pack, for example 16 × 18650 in parallel) and also runs from USB-C PD.

**Status (December 2026):** the schematic and layout are finished and pass the electrical and design-rule checks
(ERC 0, DRC 0 errors, fully routed). **No board has been built or tested yet.**

**[The forest speaker, part by part](https://hdsjulian.github.io/boombox-kicad/)**: an illustrated explainer of the whole speaker this board goes into (exploded view, the sealed box, sync in the forest, four days on battery).

**[The speaker board, part by part](https://hdsjulian.github.io/boombox-kicad/board/)**: the board's real 3D model, with each main component lifted out and explained on its own, a 3D explorer and a searchable table of all 216 parts.

![3D render, top and underside](B/layout-3d.png)

## What's on the board
- **ESP32-S3-WROOM-1** module, microSD slot (4-bit), USB-C straight to the ESP32 for programming.
- **Audio:** PCM5102A I2S DAC → TS5A22362 input switch (DAC or external line input) → TPA3118D2 class-D amp, stereo, about 17 W per channel into 4 Ω (limited by the amp's PLIMIT setting so every supply gives the same loudness).
- **Battery:** 1S pack on an XT30 connector, P-MOSFET battery switch driven by an outside panel switch (cuts the pack for transport), TPS61288 boost to 12.2 V for the amp. No charger on the board.
- **USB-C:** CH224Q PD trigger asks for 15 V, TPS259474L eFuse with soft start and over-voltage cut-off (about 19.2 V), so the board never takes 20 V.
- **Logic power:** LM66200 picks the higher of battery and USB 5 V, TPS63020 makes 3.3 V.
- **Sensing:** battery voltage divider, board NTC and an input for a pack NTC.
- **UI:** reset, boot and four spare buttons, a slide switch, status LED, pads for an outside power switch / LED / reset.
- Optional headers (not fitted): programming/UART, a remote USB-C port, and two 1×7 shield headers.

## Folders
| Path | What it is |
|---|---|
| `B/B.kicad_pro` | The KiCad project. Open this in KiCad 10. |
| `B/*.kicad_sch` | Schematic: root sheet plus power, audio, mcu, storage and ui sheets. |
| `B/B.kicad_pcb` | The board. |
| `B/library/` | Project symbol and footprint libraries, with 3D models. KiCad finds them automatically (paths are relative to the project). |
| `B/production/` | Files for JLCPCB: Gerber/drill zip, BOM, placement file, assembly drawings, rotation checklist. |
| `B/*.png` | Pictures of the layout. `layout-amp-area.png` and `layout-boost-area.png` are older close-ups. |
| `project-status.md` | Detailed design notes: circuit, pin map, firmware notes, decisions log, open items. |
| `chassis-brief.md` | Board size, heights, holes and connector positions for designing the enclosure. |

## Ordering at JLCPCB
1. PCB: upload `B/production/B-gerbers-JLC.zip` (4 layers, 1.6 mm).
2. Assembly: parts sit on **both sides**. Upload `BOM-JLC.csv` and `CPL-JLC.csv`.
3. In JLC's placement preview, check the rotation of each part listed in `needs_check.txt`.
4. J1, J2, J7 and J10 are through-hole connectors: order them with JLC's through-hole assembly, or remove them from the BOM and solder them by hand.

## Firmware notes (short version)
- IO17 **BOOST_ON** must be driven high to play on battery (the boost is off by default).
- Never ask the CH224Q for 20 V; 9, 12 and 15 V are fine.
- More in `project-status.md` (ESP32 pin map and "Firmware-relevant notes").

## Credits
Footprints, symbols and 3D models in `B/library/` for the JLC parts were generated from JLC/EasyEDA's parts library with JLC2KiCadLib.
Standard parts use KiCad's own libraries.
