# Boombox board: project status for the overview chat

Status: 2026-12-01, early morning. The board is finished: fully routed, 0 design-rule errors, silkscreen done, JLC production files in `B/production/`. Since the last status: USB capped at 15 V, boost off by default. Written from the working chat, which does the KiCad design.
Related file: `chassis-brief.md` (in the same folder) is the brief for the chassis chat: board size, heights, holes, connector positions.

## 1. What the project is
- One "universal" ESP32-S3 speaker board, designed in KiCad 10. Project folder `Boombox_Kicad/B/`, project name "B". It is built to be assembled by JLCPCB with JLC parts.
- "Universal" means one board for two 3D-printed back parts: one sealed, and one with a cable through the back.
- Main use case: the forest speaker. It's a sealed DN110 pipe (bore about 104.6 mm) with a 1S pack of 16 × 18650 cells in parallel. The pack is charged outside the speaker, so there is no charger on the board. The brief is in `~/Downloads/forest-speaker-prompt.md`.
- Second use case: about five speakers set up indoors and powered over USB-C cables.

## 2. Circuit (schematic finished; all parts have JLC/LCSC numbers)
### Power path
- **Battery input and switch:** pack → XT30 connector J10 → battery switch Q3 (P-MOSFET HSBA90P02) → VBAT.
  - Q3 is switched by an outside panel switch on pads J13. Switch open = battery disconnected, about 1 µA leakage, so the sealed box can be transported switched off.
- **Boost (U7, TPS61288):** VBAT (3–4.2 V) → 12.2 V "VBOOST". Boost coil L5, 1000 µF bulk cap C53 on the battery side.
  - The boost is off by default. The ESP32 switches it on with IO17 (BOOST_ON, high = on). R39 pulls BOOST_EN low; R42 1 kΩ connects IO17 to BOOST_EN. (Changed 2026-12-01; before, IO17 switched it off through transistor Q2, which is gone.)
- **USB-C (J8 on the board, or J9 pads for a port mounted in the chassis):**
  - 5 A fuse F1, TVS diode D4 (SMAJ16A, 16 V stand-off, since 2026-12-01), then "VBUS_F".
  - PD trigger U5 (CH224Q) asks the charger for 15 V by default. **Firmware must not request 20 V:** since 2026-12-01 the eFuse U12 cuts off above about 19.2 V (USB is capped at 15 V; 20 V would not be louder anyway because of the amp's power limit).
- **VSYS:** VBOOST (through SS54 diode D5) and VBUS_F (through eFuse U12) are combined into VSYS (about 12–15 V). VSYS feeds the amp.
  - **USB eFuse U12 (TPS259474L, added 2026-11-30, replaces diode D6):** soft start, so the charger sees about 1 A charging the 440 µF amp caps instead of a hard short (the review's critical point).
    - It switches on only above about 6.8 V input: EN/UVLO divider R67 47 kΩ (from VBUS) / R73 10 kΩ, off again below 6.2 V. USB starts at 5 V, so U12 stays off until the PD trigger has negotiated 9–15 V. No PD contract = no USB power into VSYS.
    - This replaced a first version that gated EN with the CH224Q's PG signal through a transistor (Q4). Same behaviour, two parts fewer, and no long control trace through the crowded battery area.
    - Settings: soft start C84 1 nF (about 2 V/ms, about 1 A into 440 µF); current limit R70 1 kΩ = 3.3 A; overload timer C85 10 nF ≈ 8 ms; over-voltage cut-off R68/R69 15k/1k ≈ 19.2 V (since 2026-12-01; was 24.7 V). 15 V plus tolerance passes, 20 V is refused.
    - True reverse blocking: VSYS from the boost can't feed back into USB. On a fault it latches off; unplug and replug USB to reset.
- **Battery switch soft turn-on (2026-11-30):** Q3's gate network is now R55 10 kΩ / R56 1.5 kΩ with C89 220 nF gate-drain. Q3 ramps in about 1 ms (about 6 A into C53 instead of a hard short) and turns off in about 5 ms. Panel switch current is now about 0.4 mA.
- **Boost start:** since 2026-12-01 the boost starts only when the firmware sets BOOST_ON, long after the switch-on surge has settled. C90 220 nF on BOOST_EN (with R42 1 kΩ) just smooths the edge. C91 (10 µF 50 V) is an extra ceramic at the boost input, next to C53.
- **+5V:** U9 TPS54202 buck converter (coil L6). Feeds the shield and the logic power selector.
  - Changed 2026-11-30: U9 takes its input from the USB side (VBUS_F), no longer from VSYS. So +5V exists only while USB-C is plugged in.
- **Logic power:** V_LOGIC comes from U10 (LM66200), which passes whichever is higher, VBAT or +5V.
  - On battery (boost on or off): no +5V, so the ESP32 always runs straight from the battery.
  - On USB-C: +5V (higher) takes over, so the logic doesn't drain the battery.
  - Why it changed: before, the ESP32 was powered through boost → 12 V → 5 V buck while playing on battery, costing about 0.15 W (about 5% of playing time). The user spotted it.
  - Trade-off accepted: the shield header's +5V pin only works on USB.
  - U8 (TPS63020 buck-boost, coil L7) makes +3V3 from V_LOGIC.
  - +3V3 feeds the ESP32 and the DAC. The DAC has its own filtered 3.3 V through ferrite bead FB1.
  - The ESP32 keeps running from USB-C even when the battery switch is off.

### Audio path
- **DAC:** the ESP32 sends I2S to U2 (PCM5102A). Its outputs go through an RC filter (R1/R2 1.5 kΩ since 2026-11-30, C11/C12 2.2 nF), which is also the top half of the level divider (see below).
- **Input switch (new on 2026-11-30):** U11 (TS5A22362) chooses what the amp gets.
  - The DAC (default), or the external input "EXT_IN": J3 pads (L, GND, R) or the shield header J4 pins 4/6.
  - It's controlled by ESP32 IO16 (AUDIO_SEL). R58 pulls it to "DAC" while the ESP32 is off or booting.
  - The external input has ESD diodes (D9/D10).
  - Limit: on 3.3 V the switch passes −2.2 V to +3.3 V.
  - **Level dividers (2026-11-30, review point 4):** both sources are scaled down in front of the switch.
    - DAC: the DAC filter resistors R1/R2 are now 1.5 kΩ (were 470 Ω) and form the top of the divider; R65/R66 1 kΩ to ground are the bottom. ×0.4: DAC full scale (2.97 V peak) → 1.19 V peak, which is exactly where the amp clips on battery (1.18 V). The filter corner with C11/C12 stays about 120 kHz. No more −3 dBFS limit in firmware.
    - A first version used two extra series resistors (R63/R64); they were dropped because they could not be routed around U11.
    - External: R59/R60 10 kΩ over R61/R62 6.8 kΩ = ×0.4. A 2 V rms line source → 1.13 V peak.
    - Both stay inside the switch's −2.2 … +3.3 V range.
  - This replaced the solder jumpers JP2/JP3. With those, switching to an external source meant cutting jumpers, which the user rejected.
- **Amp:** U1 (TPA3118D2), stereo, bridged outputs, 20 dB gain, runs from VSYS. Its exposed pad is soldered to the board, with no heatsink.
  - **Power limit (2026-11-30, review point 11):** PLIMIT divider R6 100 kΩ / R7 75 kΩ from GVDD plus C18 1 µF, all fitted. That limits the output to about 11.8 V peak (about 17 W per channel into 4 Ω), the same as on battery, so USB at 15 V isn't louder and can't over-drive a small driver.
  - LC output filters L1–L4 (10 µH) plus output capacitors and RC snubbers.
  - Speaker outputs J1 (left) and J2 (right) are JST VH 2-pin connectors.
- **Mic:** an external I2S MEMS mic module (INMP441/ICS-43434) on a cable to the JST PH socket J7. There is no mic on the board.

### Other
- microSD J6 (TF-01A, push-push), 4-bit SDMMC.
- UI:
  - Tact switches: SW1 = reset, SW2 = boot / button 1, SW3–SW6 = spare buttons with no function yet.
  - SW7 = slide switch read by the ESP32 (IO15). Its meaning is not decided.
  - Status LED D1 on top.
- Shield headers (not fitted): J4 (power + analog) and J12 (digital, I2S + I2C), 1×7 each, on opposite board edges. Keying is still open (see section 6).
- Programming / UART pads J5. USB data goes directly to the ESP32 (IO19/20).
- **Temperature (added 2026-11-30):**
  - TH1 is a 10 kΩ NTC on the board (underside, near the boost output), read on IO1 through R71 10 kΩ / C93.
  - NTC_PACK: an optional 10 kΩ NTC in the battery pack on panel pads J13 pad 6 + pad 4 (ground), read on IO8 through R72 10 kΩ / C94, with ESD diode D11. Open (no sensor) reads as full scale.
- **Battery level:** the VBAT_SENSE divider R40 100 kΩ / R41 150 kΩ + C47 on IO2 (ADC), the same idea as on Blinky. 4.2 V reads as 2.52 V; about 17 µA, only while Q3 is on. Firmware turns the voltage into % with a table; read it averaged or in quiet moments, since the voltage dips on loud bass (only a little with 16 cells in parallel).
  - A MAX17048 fuel gauge was added and removed again on 2026-11-30 (user's choice after comparing with Blinky): the divider was already there, and the gauge added cost and routing trouble for a modest gain.

### ESP32 pin map (from the MCU sheet)
- IO0: BOOT / BTN1. IO1: NTC_BOARD (ADC, new). IO2: VBAT_SENSE (ADC). IO3: SD_CD.
- IO8: NTC_PACK (ADC, new).
- IO4–7: BTN2–5.
- IO9–14: SD card.
- IO15: MODE_SW.
- IO16: AUDIO_SEL (new). IO17: BOOST_ON (high = boost on, default off). IO18: PD_PG.
- IO19/20: USB.
- IO21: AMP_SHDN.
- IO38–41: I2S DOUT / LRCK / BCK / MCLK. IO42: MIC_SD.
- IO43/44: UART0.
- IO45: DAC_XSMT. It's a strapping pin and must be low at reset; it has a 100 kΩ pull-down.
- IO46: LED.
- IO47/48: I2C (CH224Q at 0x22/0x23).
- Spare: none of IO1/IO8 any more (both are NTC inputs now).

### Firmware-relevant notes
- AUDIO_SEL: low = DAC, high = external input.
- The DAC can now run at full scale: the dividers keep it inside the switch's range and just under the amp's clipping point.
- DAC_XSMT high un-mutes the DAC.
- AMP_SHDN, BOOST_ON and PD_PG are as listed above.
- BOOST_ON: drive IO17 high to play on battery. While the ESP32 boots, sleeps with IO17 floating, or is held in reset, the boost stays off.
- Never ask the CH224Q (I2C 0x22/0x23) for 20 V: the eFuse cuts off above about 19.2 V. 9 V, 12 V and 15 V are fine.
- USB power reaches VSYS only once the PD contract has raised VBUS above about 6.8 V (PD_PG low tells the firmware the same). If the eFuse latches off (short, overload over 3.3 A for about 8 ms), replug USB.
- Battery: VBAT_SENSE on IO2, ×0.6 divider (VBAT = reading / 0.6). Map to % with a Li-ion table; average over a few seconds or sample when the music is quiet.
- Temperature: NTC_BOARD and NTC_PACK are 10 kΩ NTC over 10 kΩ pull-ups to 3.3 V (both on ADC1, usable with WiFi). Suggested: turn the volume down above about 50 °C pack / 70 °C board, and stop above 60 / 85 °C. These numbers are a starting point, to be tuned.

## 3. Part sourcing (JLC)
- Every fitted part has an LCSC number. Resistors and capacitors are JLC "Basic" parts where possible (no feeder fee).
- Four Extended parts were kept on purpose because TI's values matter (user's choice): R11–R15 3.3 Ω, R45 36.5 kΩ, R54 180 kΩ, C31–C34 680 nF.
- Extended ICs (about $3 feeder fee each): TPS61288, CH224Q, LM66200, TPS63020, TPS54202, TPA3118, HSBA90P02, TS5A22362 and others.

## 4. Decisions log (most recent last)
- 2026-11-26:
  - Use 1S battery with boost to 12 V, plus USB-C PD.
  - Stereo amp.
  - External mic.
  - No charger on the board.
  - The ESP32 runs from V_LOGIC (the higher of battery and +5V), so it can switch the boost off and keep running.
- 2026-11-29 (schematic):
  - Keep the four Extended parts with TI's values.
  - RELAY_EN removed (no relay).
  - Shield header split into two 1×7 (J4 + J12).
  - C64 removed.
  - Amp changed to TPA3118 with its pad soldered to the board, no heatsink.
  - Battery switch via MOSFET, chosen over a mechanical switch in the battery line as more flexible.
  - Panel pads: switch, optional "power on" LED, optional reset. The ESP32 may stay on from USB-C.
- 2026-11-29 (PCB start):
  - 4 layers.
  - 65 × 65 mm (shrunk from 70 × 70).
  - Parts on both sides: top up to about 11 mm, underside up to 2.5 mm.
- User placement directions:
  - Keep the gap between the ESP32 and the microSD free.
  - Mic socket J7 below the microSD.
  - J12 top-left with pin 1 level with J4's pin 1.
  - USB-C J8 below J12 on the left edge.
- 2026-11-29: the user insisted on reviewing main parts first: no resistors, capacitors, coils, diodes or traces until asked. Overviews were wanted after each step.
- 2026-11-30:
  - The user then said "place all and draw lines".
  - Approved downloading the free Freerouting autorouter (command-line version 2.6.0, checksum verified, kept in the session's scratch folder).
  - Asked whether resistors, capacitors and coils can be hidden in the view. KiCad 10 can't hide parts by name or type. So all small parts were placed on the underside, and "Show only front layers" now shows only the main parts, coils and big caps.
- 2026-11-30: external audio input switching. The user chose "electronic switch" (U11, see section 2) over solder jumpers or a jack with built-in switch contacts.
- 2026-11-30: the 5 V buck U9 now runs from USB (VBUS_F), so on battery the ESP32 runs straight from the battery (see section 2). A "battery always first" chip such as the TPS2121 was rejected: it would drain the battery in the indoor USB setup.
- 2026-11-30 (afternoon): an outside design review (`~/Downloads/boombox-pcb-critique.md`) was answered point by point, then the user said "work in the feedback, add the temp sensor, add a way of measuring the battery level". Done:
  - **USB inrush (critical):** D6 replaced by eFuse U12 with soft start, current limit, over-voltage cut-off and reverse blocking, switched on by the PD trigger's PG.
  - **Analog levels:** dividers in front of the input switch, for both the DAC and the external input.
  - **Amp power limit:** PLIMIT divider fitted (about 11.8 V peak in every supply mode).
  - **Battery switch surge:** Q3 turns on in about 1 ms (gate-drain cap). The boost start is delayed about 8 ms.
  - **Boost input:** C55 100 nF moved right next to U7's VIN pin; extra 10 µF C91 near C53.
  - **DAC layout:** charge-pump cap C9 about 1 mm from its pins (was 4 mm), C10 about 2 mm (was 5 mm), LDO caps C8/C7 right above the pin row (was 5 mm).
  - **Temperature:** board NTC TH1 and an input for a pack NTC on J13 pad 6.
  - **Battery level:** kept the existing VBAT_SENSE divider (a MAX17048 gauge was tried and dropped).
  - Not done, on purpose:
    - The review's idle-power point (10) is measured on the prototype, not designed now.
    - Remote diagnostics (12) are now mostly covered by VBAT_SENSE, the two NTCs and PD_PG.
    - USB data-pair routing (7): full-speed USB at 12 Mbit/s works with the current routing. Tidy it if the board gets reworked anyway.
  - Where the board was too tight, 14 of the new small parts are 0402 instead of 0603, all JLC Basic parts. The OVLO divider is 100 kΩ / 5.1 kΩ because 5.6 kΩ isn't Basic in 0402.

- 2026-12-01: second outside review (`~/Downloads/boombox-pcb-feedback-rev2.md`). Fixed the confirmed items:
  - J13 notes now match the pads: 1–2 power switch, 3–4 LED, 5 + 4 (GND) reset, 6 + 4 (GND) pack NTC. The old "5-6 reset" text would have wired reset onto the thermistor input.
  - U10 (LM66200) footprint: pad rows moved to TI's 1.48 mm spacing (were 1.28 mm), pads 0.3 × 0.67 mm as in TI's land pattern; traces still land on the pads.
  - C54/C71 value text corrected to "10u 50V" (all three 10 µF parts are C13585).
  - J9's VBUS feed widened from 0.15 mm (see PCB status).
- 2026-12-01: the user approved two changes from that review:
  - **USB capped at 15 V:** TVS D4 is now an SMAJ16A (C364288). The eFuse over-voltage divider R68/R69 is 15 kΩ / 1 kΩ (C25756 / C11702), cut-off about 19.2 V. The 20 V setting brought no extra loudness because of the amp's power limit.
  - **Boost off by default:** R39 is a pull-down on BOOST_EN, R42 (now 1 kΩ, C21190) feeds BOOST_EN from IO17, which is renamed BOOST_ON. Transistor Q2 removed.
  - Still a firmware idea only: limit the volume by the negotiated PD voltage/current.
- 2026-12-01: board finished.
  - Every connection routed, including AUDIO_SEL and EXT_ATT_L (EXT_ATT_L needed C83 moved 0.5 mm and a short hand-routed link under U11).
  - L4 moved 0.16 mm, so its courtyard no longer touches H4's keep-out. 0 design-rule errors.
  - All loose trace ends removed or trimmed.
  - Silkscreen: 0.8 mm reference labels (0.15 mm line) next to 51 parts, kept off the large part bodies where there is room. Resistors and capacitors have no silk labels (the board is too dense); every part is named in the assembly drawings. The XT30 "+"/"−" and C53's "+" were moved next to their pads (the XT30 "−" used to sit off the board edge).
  - Production files made (see section 5).
## 5. PCB status
- **Board:** 65 × 65 × 1.6 mm, 4 layers.
  - Top: parts and traces.
  - Inner 1: solid ground.
  - Inner 2: traces plus power islands (+3V3 top, VSYS right, VBAT left).
  - Underside: small parts and traces.
- **Holes:** 4 × M3, at (3.6, 3.6), (61.4, 3.6), (3.6, 61.4), (61.4, 30.8). The pattern is asymmetric, so the board fits only one way.
- **Antenna:** the ESP32 antenna sticks out 6.4 mm past the top edge.
- **Placement (all about 190 parts placed, no overlaps):**
  - Top: connectors, ESP32, microSD, switches, the four amp coils L1–L4 as a 2 × 2 block bottom-right, boost coil L5, the 220 µF caps C25/C28, C53, coils L6/L7, panel pads J13 top-left, LED D1.
  - Underside: all ICs except the ESP32, and every resistor, small capacitor and diode.
  - The amp U1 sits under the amp coils, rotated so each output reaches its coil within a few mm. That needed a footprint variant without the copper copy on the top side.
  - The boost U7 sits under its coil L5. Q3 sits between the XT30 and L5.
  - An earlier ICs-only draft had U9 only 0.8 mm from U1; the user spotted it. Every chip now has room for its own parts.
- **Routing (finished 2026-12-01, installed in `B/B.kicad_pcb`; old board backed up):**
  - Fully routed: 0 unconnected, 0 schematic mismatches, 0 design-rule errors. ERC: 0.
  - Warnings left, all known and harmless: U1's thermal vias under the amp coils (intended), U4's antenna outline past the board edge (the module overhangs on purpose), a few part outlines that touch their own pads (JLC clips silk off pads), one narrow ground spoke at the microSD, U12's pin-1 dot touching R69's outline, and an old library-copy note for J6.
  - About 1,900 trace segments and 273 vias.
  - Ground plane on inner 1. On inner 2: power islands (+3V3 top, VSYS right, VBAT left) filled around the traces routed there.
  - Pictures in the project folder: `layout-3d.png`, `layout-copper.png`, `placement-overview.png`.
  - The high-current paths are copper pours, drawn by hand: battery → MOSFET → boost coil, and the boost output. The boost switch-node vias are also hand-placed.
  - The other power and amp traces are routed at 0.3–0.4 mm. A script then widens them (up to 1.0 mm) wherever the clearance allows. The autorouter can't narrow a trace at fine-pitch pins, and 0.8 mm traces had made most power pins unroutable.
- **Design rules:** set for JLC 4-layer: 0.15 mm clearance and minimum track, 0.3/0.6 mm vias, 0.35 mm copper keep-out along the board edge.
## 6. Open items / to decide
- **Amp area hand-fixed 2026-11-30 (about 03:10, installed):**
  - Each output pin now has a 0.4 mm stub into a column of three vias right at the pin, then a copper area on the top layer to its coil. No 0.15 mm necks left.
  - Bootstrap caps C19–C22 sit in lanes next to their pins.
  - PVCC caps: C23 1 nF, C24 100 nF and C30 10 nF at pins 17–19; C26 1 nF and C27 100 nF at pins 31/32. They sit at the row ends, with ground going straight into U1's exposed pad.
  - VSYS reaches the pins through 0.8 mm vias. The R11/C29 damping network sits next to the right-hand caps.
  - Audio inputs re-routed around a no-trace zone over the output area. AMP_IN_L stays at least 2 mm and AMP_IN_R at least 1 mm from switching copper (before: 0.3–0.5 mm).
  - U1's heat vias connect solidly to ground (no thermal spokes).
  - Close-up picture: `B/layout-amp-area.png`.
- **Boost stage and VSYS fixed 2026-11-30 (installed):**
  - **Problem found:** the whole coil current of the boost (up to about 14 A at full volume) went from L5 (top) to U7 (underside) through only 1–2 small vias.
    - **Fixed:** a copper strip on both sides between U7's switch pin and L5's pad, with 10 extra vias (0.3 mm) next to the 2 existing ones.
  - **Problem found:** the amp's whole VSYS supply ran through a 0.15 mm trace. Traces routed on inner layer 2 had split the VSYS plane into three islands. The USB-C path to VSYS was only 0.3 mm.
    - **Fixed:** inner layer 2 is now kept free of other traces between the boost and the amp, so VSYS is one solid plane (about 1,440 mm²).
    - **Fixed:** 4 large vias at the boost diode D5, and copper on the top layer from the USB diode D6 through C25 to D5, with a second via at D6.
    - The displaced inner-layer traces (UART, speaker lines, a few signals) were re-routed on the other layers.
  - **Boost output loop:** U7's ground pin connects to the output capacitor C58 by a direct 0.8 mm trace. Solid zone joins on U7, C54, C58–C63, D5 and D6 (no thermal spokes), plus a ground via at C58.
  - Pictures: `B/layout-boost-area.png` (top | underside) and `B/layout-inner2-power.png` (inner layer 2: VBAT left, +3V3 top, VSYS solid lower right).
- **Review fixes laid out 2026-11-30 (afternoon):**
  - 22 new parts added to the routed board; D6 removed (and the first-version Q4, R63, R64 and the MAX17048 U13/C92 dropped again); 7 existing capacitors re-placed.
  - eFuse U12 sits in D6's old spot (underside, left of the boost). USB power comes in from the top through the existing VBUS_F copper and leaves through a VSYS strip with 4 vias into the top-layer VSYS copper.
  - Its current-limit, soft-start and timer parts sit right next to its pins, and the over-voltage divider on the other side. The enable divider R67/R73 sits between the XT30 pins; the EN line runs on the top layer.
  - The battery path (XT30 → Q3), the USB path (fuse → TVS → U12) and U12's output are drawn as locked copper, because the autorouter had cut through the pours.
  - USB VBUS from J8 to the fuse is now a copper area on the top layer. The remote-USB pads J9 keep a routed trace: a full-width lane from J9 cut the top layer in two and made the left side unroutable.
  - DAC: C9 under the charge-pump pins, C10 beside it, C8/C7 just above the pin row.
  - Boost: C55 now 1.3 mm from U7's VIN pin (was 3.3 mm).
  - TH1 sits near the boost output.
  - USB VBUS: the J8 → fuse traces were 0.3 mm over up to 9 mm; now a copper area on the top layer. J9 (remote USB): 1.0 mm traces from the pad, then a top-layer copper lane at least 0.8 mm wide (one short neck of about 0.5–0.7 mm next to J8), with the old thin traces in parallel. Fine for about 3 A.
- **Routing state, final (2026-12-01):**
  - Power checks: inner-2 VSYS plane one solid island (about 1,420 mm²), no VSYS trace under 0.3 mm, 12 boost switch-node vias, 15 VSYS vias.
  - The left half of inner layer 2 ("VBAT plane") is mostly signal traces now; VBAT current runs on the underside and top copper, which is what carries it anyway.
  - Hand-drawn, locked copper (the autorouter can't cut it): battery corridor XT30 → Q3, VBUS_F fuse → TVS → U12, U12 → VSYS vias, the U12 EN line, C89's VBAT link.
  - Pictures (refreshed 2026-12-01 from the final board): `B/layout-3d.png` (top | underside), `B/layout-copper.png`, `B/layout-inner2-power.png`, `B/placement-overview.png`, `B/layout-review-fixes.png` (eFuse/battery corner, DAC + input switch). `layout-amp-area.png` and `layout-boost-area.png` are older close-ups from before the review fixes.
- **Production files (2026-12-01), in `B/production/`:**
  - `B-gerbers-JLC.zip`: Gerbers for all 4 copper layers, mask, paste, silkscreen, outline, plus PTH/NPTH drill files. Upload this to JLC.
  - `BOM-JLC.csv` (75 lines, one per LCSC part, so JLC doesn't flag "multiple lines matched to the same part") and `CPL-JLC.csv` (200 placed parts: 25 top, 175 underside) for JLC assembly. DNP parts (the pin headers, C46/C52, R5, R48/R49) and JP1 are left out.
  - `assembly-top.pdf` / `assembly-bottom.pdf`: every part's name on the fab layer, for finding parts during bring-up (underside drawn mirrored, as seen from below).
  - `needs_check.txt`: parts whose rotation must be checked in JLC's placement preview (J8, J1/J2, J7, D1, D5, Q1, and U1/U2/U5/U9), and the through-hole parts.
  - Use these two files rather than the Fabrication Toolkit's `bom.csv` / `positions.csv`: the toolkit splits one part over several lines when the value text differs (22 lines left unconfirmed at JLC, order quantity 0), and it turns U1/U2/U5/U9 by its name table.
  - Keep KiCad closed while scripts change `B.kicad_pro`: on 2026-12-01 a KiCad session open since 26 Nov wrote its old in-memory settings back over the file (net classes and JLC rules lost; restored from git).
  - Older Fabrication Toolkit output from 30 Nov (before the review fixes) moved to `production/old-fabrication-toolkit-2026-11-30/`. Don't upload those.
- **Ordering notes:**
  - Parts sit on both sides, so this is a double-sided assembly order at JLC (costs more than one side).
  - Through-hole parts J1, J2 (JST VH), J7 (JST PH) and J10 (XT30) have LCSC numbers. Either order them with JLC's through-hole assembly or remove them from the BOM and solder them by hand.
  - In JLC's placement preview, check the rotation of every part listed in `needs_check.txt`. The file's rotations match the Fabrication Toolkit's for 171 of 176 parts; the 4 ICs where they differ are JLC-library footprints, which should need no correction.
- Optional: give U8/U9's switch nodes the same by-eye check (smaller currents, about 1–2 A).
- Shield keying: two equal 1×7 rows also fit a shield turned 180°. Suggestion: make J12 a 1×8, or use an asymmetric standoff.
- SW3–SW6 have no function yet. Removing them would free about 230 mm² of top space.
- SW7's meaning isn't decided. One option: firmware uses it for DAC vs external input.
- Panel LED, reset and pack NTC: pads exist, and the user decides later whether to fit them.
- Firmware to-do from the review fixes: drive BOOST_ON (IO17) high to play on battery; never request 20 V; temperature limits (NTC_BOARD on IO1, NTC_PACK on IO8); battery % from VBAT_SENSE (IO2); USB only powers the amp after a PD contract.
- Measure on the prototype (review point 10): current at silence, quiet and normal playback, WiFi/SD activity; then decide whether firmware should switch the boost/amp off in pauses.
- CH224Q USB data lines (DP/DM) left floating: to check on a breadboard.
- No 3D models yet for J1/J2, J8, J10, C53, U7, and the TS5A22362 model orientation is unchecked.
- Smaller amp output coils would free board space; idea only, not decided.

## 7. Where things are
- KiCad project: `Boombox_Kicad/B/`. Schematic sheets: root, audio, mcu, storage, ui, power. Project libraries: `library/symbol/boombox.kicad_sym` and `library/boombox.pretty` (with `packages3d`).
- The KiCad files are the source of truth. The generator and layout scripts live in the session's temporary scratch folder, which may disappear.
- Backups (scratch folder): before LCSC, notes, relay removal, shield split, C64 removal, TPA3118, PCB, two-sided, cap removal, L/D removal, J7/J8 move, battery switch, layout, switch, U9 input, routing, amp fix, power fix, review fixes ("backup-before-feedback": the board and sheets as they were before this afternoon's changes).
- Review-fix scripts (scratch folder): `gen/patch_feedback.py` (schematic), `pcbtools/add_feedback.py` (parts onto the routed board), `pcbtools/vbus_fix.py` (VBUS copper), `pcbtools/protect.py` (battery-corridor keep-out while routing).
- Final-board scripts (scratch folder): `gen/patch_rev3.py` (15 V cap + boost off), `pcbtools/trim_dangling.py` (loose trace ends), `pcbtools/silk_pass.py` (silkscreen labels), `pcbtools/make_jlc.py` (JLC BOM + placement file). Backups `backup-before-rev3` and `backup-before-final` hold the sheets and board from before these steps.
- GitHub (public, since 2026-12-01): https://github.com/hdsjulian/boombox-kicad. Local folder `Boombox_Kicad/` is the git working copy; `.gitignore` leaves out KiCad backups, local settings and the old production files.
