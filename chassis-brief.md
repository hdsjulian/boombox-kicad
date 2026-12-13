# Boombox board: brief for the chassis design

Status 2026-11-30 (afternoon): all parts are placed and routed; design-review fixes added (USB soft start, battery gauge, temperature sensors). Positions of connectors, coils and big capacitors are below and did not change.

## Board
- 65 × 65 mm rectangle, 1.6 mm thick, 4-layer, parts on both sides.
- Coordinates below: origin at the top-left corner, seen from the top side, x to the right, y downward, in mm. "Top edge" = y 0.
- Use case: lies flat on top of the 16-cell holder inside the DN110 pipe (bore about 104.6 mm). The diagonal is 91.9 mm, so the corners sit about 6 mm from the pipe wall and the edge centres about 20 mm from it.

## Height envelope
- Top side: up to about 11 mm. Tallest parts: XT30 (about 10–11 mm), 1000 µF cap C53 (6.3 mm dia × 10 mm), 220 µF caps (8 mm dia × 9 mm), speaker connectors (9.4 mm), pin headers (8.5 mm).
- Underside: parts up to 2.5 mm. Through-hole pins stick out about 2 mm, so plan at least 3 mm of clear space under the board (e.g. 5 mm standoffs).
- Total without plugs: about 15 mm (11 + 1.6 + 2.5). Mated plugs and cables add height (see Connectors).

## Mounting
- 4 × M3 holes (3.2 mm), keep a 7 mm circle around each free of parts on both sides:
  - H1 (3.6, 3.6), H2 (61.4, 3.6), H3 (3.6, 61.4), H4 (61.4, 30.8).
- The pattern is asymmetric (H4 sits at mid right edge), so the board fits only one way round.

## Antenna
- The ESP32-S3-WROOM-1 module sits at the top edge, x 11.0–30.0. Its antenna sticks out 6.4 mm past the board edge (y −6.4 to 0).
- Keep metal away from the antenna: no screws, brackets or battery cells directly below or beside it. Ideally ≥ 10–15 mm, more is better; the plastic pipe itself is fine.
- H1 (3.6, 3.6) is the hole closest to the antenna: use a nylon screw and standoff there (metal is fine at H2–H4).

## Connectors (all on the top side)
| Ref | What | Position (x, y box) | Mates from | Notes |
|---|---|---|---|---|
| J8 | USB-C receptacle (power + data) | x 0.1–9.6, y 26.7–37.3; opening at the left edge, centre y 32 | the left, horizontally | A USB-C plug needs about 20–25 mm beyond the edge plus cable bend. That does not fit inside the pipe (about 20 mm to the wall), so the pipe version uses J9 instead. |
| J9 | Pads for a remote USB-C port (6 wires) | x 0.7–17.0, y 48.2–51.8 | wires soldered from above | For a chassis-mounted USB-C (e.g. in the plug/back part). Same signals as J8. |
| J10 | XT30 battery connector (vertical, male) | x 0.5–11.7, y 39.9–46.1 | above | Plugged in, about 25 mm total height including the plug; leads go down to the cell holder. |
| J1, J2 | Speaker L / R, JST VH 2-pin, vertical | J1 x 18.3–27.2, J2 x 27.4–36.3, both y 55.3–64.8 | above | With plugs about 15–17 mm tall; cables run down to the driver(s). |
| J7 | Socket for the external mic cable, JST PH 6-pin, vertical | x 39.5–54.5, y 16.3–21.8 | above | Plug height about 8–9 mm. Mic cable runs to the drip edge. |
| J3 | External line input pads (L, GND, R), 2.54 mm pitch | pads at x 27.4 / 29.9 / 32.5, y 31.8 | wires soldered from above | For a chassis audio jack. The ESP32 switches the amp between its own audio and this input (no jumpers). |
| J6 | microSD, push-push | x 37.6–54.4, y 0.3–15.9; card goes in from the top edge | the top edge, horizontally | About 18 mm from the edge to the pipe wall there; the card is 15 mm long, so access is tight. |

## Shield headers (optional add-on board)
- J12 (left) and J4 (right): 1×7 male pin headers, 2.54 mm pitch, pins 8.5 mm tall.
- Rows at x 2.08 and x 63.04 (60.96 mm apart = 24 × 2.54), pins from y 9.5 (pin 1) to y 24.74 (pin 7).
- A shield would stack above the board; add its height to the envelope.

## Switches (top side, for setup; none needed in normal use)
| Ref | Use | Centre |
|---|---|---|
| SW1 | Reset | (38.1, 24.8) |
| SW2 | Boot / button 1 | (46.1, 24.8) |
| SW3–SW6 | Spare buttons 2–5 (no function assigned yet) | (54.1, 24.8), (38.1, 30.8), (46.1, 30.8), (54.1, 30.8) |
| SW7 | Slide switch, mode input (meaning not decided) | (29.0, 25.0) |
- Tact switches are 5.1 × 5.1 mm. Reaching them through a lid would need actuator extensions.

## Panel cable (the only control on the outside)
- One 6-pad row (J13, 2.54 mm pitch, top-left of the board, pins at x 7.5, y 10.5–23.2) with thin wires to the chassis:
  - pads 1–2: power switch, closed = on, open = off. It only carries about 0.4 mA, so any small sealed switch works, including a reed switch worked by a magnet through a closed wall (no hole).
  - pads 3–4: optional "power on" LED (resistor is on the board).
  - pad 5 + pad 4 (ground): optional reset button.
  - pad 6 + pad 4 (ground): **battery-pack temperature sensor** (changed 2026-11-30, pad 6 used to be ground). A 10 kΩ NTC thermistor (B ≈ 3380–3950) taped or glued between the cells in the middle of the pack, on two thin wires. Without it the firmware reads "no sensor".
  - Pad 4 is the shared ground for the LED, reset and NTC wires.
- Switch off = the battery is disconnected on the board (about 1 µA left), so the sealed box can be transported switched off. With USB-C plugged in, the ESP32 keeps running regardless of the switch.
- For storage, the XT30 can still be unplugged as a hard disconnect.

## Heat
- Main heat sources: amplifier (underside, x 45–57, y 48–58, under the amp coils; up to a few W at full volume, spread into the board) and the 12 V boost converter (underside, x 17–22, y 28–33, under the boost coil L5).
- Don't press foam or insulation against either side of the board, and keep some air around it.
- Temperature sensing (added 2026-11-30): a board thermistor TH1 on the underside between the boost and the amp, plus the optional pack thermistor on J13 pad 6 (see Panel cable). The firmware can turn the volume down or shut off when either gets too warm.
- Sealed pipe: the inside air warms roughly 3–5 °C per watt of continuous heat. The driver's voice coil is the biggest heat source at volume.

## Coils and big capacitors (top side, placed 2026-11-30)
| Ref | What | Box (x, y) | Height |
|---|---|---|---|
| L1–L4 | Amp output coils, 2 × 2 block | x 37–65, y 34–65 | 6.5 mm |
| L5 | Boost coil | x 11.9–25.5, y 28.8–45.0 | 6 mm |
| C25, C28 | 220 µF caps | x 25.6–36.4, y 34.4–53.0 | about 9 mm |
| C53 | 1000 µF cap | x 17.5–25.0, y 45.3–55.0 | about 10 mm |
| L6, L7 | Small coils (5 V and 3.3 V) | x 10.1–23.4, y 20.9–26.7 | 4 mm |
| D1 | Status LED (visible from the top) | at (59.6, 24.5) | 0.8 mm |
- Panel cable pads J13: top-left between J12 and the ESP32, pins at x 7.5, y 10.5 to 23.2.
- Every other small part (resistors, small capacitors, diodes, ICs) sits on the underside, max 2.5 mm.
- Plan for about 11 mm height over the whole top side.
