# Round Boombox · 5 V USB-C and 1S top-up charging

**Unrouted placement study. Do not fabricate or connect cells.** Open B.kicad_pro
in KiCad 10. The shared libraries live in ../B/library. Everything under
B/production belongs to the square Rev 4 board.

The 98 mm outline has one flat edge for the antenna and card slot. The four
mounting holes retain the lid pattern. All 194 fitted components face the
cartridge. J8 is a candidate GT-USB-7051A vertical socket. For a panel port,
omit J8 and wire J9 instead. J1 and J2 are vertical JST VH, J10 is an XT30.
J4 pin 1 is open. The former 5 V shield supply is gone.

## Power paths

| Operating condition | Intended behaviour |
|---|---|
| Battery only, switch on | U13 passes the pack voltage to U8. Q3 feeds U7 for playback. |
| USB and battery, switch on | U13 supplies logic and can charge the pack. U7 still runs from the switched pack. Loud playback can drain the pack. |
| USB and battery, switch off | Q3 disconnects the amplifier branch. USB wakes U8 so firmware can supervise charging. |
| USB only | Programming and diagnostics. Keep the amplifier and boost off. Verify cold start at the permitted source current. |
| Battery only, switch off | D12 and R82/R83 allow U8 to shut down. U13 remains connected to the pack. Measure standby drain before storage. |

U13 BAT connects to the protected pack terminal BAT_RAW upstream of Q3.
U13 SYS is V_LOGIC. The board net VSYS belongs to the amplifier after D5.
The amplifier bypasses the charger power path so playback current does not
pass through its BATFET. The charger cannot measure net cell current while
that load runs. Validate termination with playback stopped. Use the existing
external chargers for faster turnaround.

## Firmware and validation still required

- U14 is a sink-only [TUSB320](https://www.ti.com/lit/ds/symlink/tusb320.pdf)
  at 0x60. Follow TI's dead-battery startup sequence. Poll attachment and
  advertised current, including changes while connected. There is no PD
  request and no connection from VBUS to the amplifier rail.
- U13 is a [BQ25601](https://www.ti.com/lit/ds/symlink/bq25601.pdf) at 0x6B.
  R77 selects its 500 mA initial limit. This does not grant permission to
  draw 500 mA from every host. Verify pre-enumeration, suspend, inrush and
  source-change behaviour. Keep radio and amp loads off during USB startup.
  Keep OTG off. Budget the entire input, including logic, within source limits.
- IO18 now drives CHG_ARM. Start low. R79 holds Q4 off and R78 pulls CE high.
  Only arm after validating the protected pack, temperature, input budget,
  charge profile and register readback. Disarm on faults, detach or uncertain
  source state. Verify watchdog expiry, GPIO boot pulses, stuck firmware,
  brownouts and charger reset defaults. The circuit has no independent MCU
  heartbeat interlock. Legacy firmware is incompatible.
- J14 takes a dedicated 103AT-2 pack thermistor. J13.6 remains the independent
  ESP32 pack temperature measurement. Verify the actual cell limits against
  the TS network and component tolerances, including open and short faults.
  Check the sealed enclosure thermally. A separately protected, fused 1S pack
  with individual cell protection and a compatible common charge/discharge
  port is assumed. The charger does not replace pack protection.
- A 47 Ah pack at an illustrative 2 A needs at least 23.5 hours from empty.
  The default fast-charge safety timer is 10 hours, subject to timer slowdown.
  Expect partial top-ups. Keep safety timers enabled and investigate timeout
  faults before resuming. No charge profile has been qualified.
- IO17 controls the boost on either source. Require a valid switched pack,
  keep the amp muted until IO7 confirms the rail and recheck on pack removal.
  Verify battery detection when the charger can bias BAT with the pack absent.

## Layout and checks

KiCad 10.0.7 reports clean ERC and schematic parity, 499 unconnected items,
five silkscreen warnings and two library differences (J6 and J8). Placement
and 3D models are provisional. Check the lid, cable bends, panel openings,
J14 reach, card clearance and shield spacing. Review input protection,
effective ceramic capacitance, L8 current and saturation, switching loops,
thermal pads, return paths and high-current traces before ordering. Refresh
the interactive model and part positions in ../docs/round after layout changes.

Run from the repository root with kicad-cli on PATH.

```sh
kicad-cli sch erc -o /tmp/round-erc.txt round/B.kicad_sch
kicad-cli sch export netlist --format kicadxml -o /tmp/round.xml round/B.kicad_sch
python3 round/check_power.py /tmp/round.xml
kicad-cli pcb drc --schematic-parity -o /tmp/round-drc.txt round/B.kicad_pcb
```
