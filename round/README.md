# Round Boombox · placement study

Open B.kicad_pro in KiCad 10. The shared libraries live in ../B/library.
The square board and all B/production files belong to the separate Rev 4 design.

**Unrouted. Do not fabricate.** The 98 mm circle has a chord 35.5 mm above
the centre for the module antenna and card slot. The four hole centres
retain the lid pattern. All 201 BOM components face the cartridge.
J8 is a candidate GT-USB-7051A vertical socket. Leave it off when using
J9 for a remote receptacle. J1 and J2 retain vertical JST VH, J10 retains XT30.

KiCad 10.0.7 reports clean ERC and schematic parity, 499 unconnected items,
seven silkscreen warnings and two library differences (J6 and J8).
Recheck the footprint drawings, solder mask, assembly clearances and mated
plug volumes before final placement. Test the lid button, antenna, card travel,
wire channels, extraction knob and cable bends against the physical assembly.
Review optional header spacing before using any shield.

Place bypass capacitors and feedback networks against the IC pins before
routing. Review switching loops, return paths, thermal vias and plane splits.
Add reference and connector markings. Repeat DRC and fit checks before
generating new manufacturing files.

The interactive study lives in ../docs/round. Its model and part positions
are snapshots. Refresh both when placement changes.
