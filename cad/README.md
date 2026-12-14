# Forest speaker • DN110 mechanical prototypes

Two printable architectures share one Ø98 mm round PCB interface, one lift-out cartridge, one lid and the complete lower end. All dimensions in mm. This is a fit and acoustic prototype. The contact boards, battery protection, seals and a rated suspension have not been engineered or tested here. Use inert cell gauges and external bench audio for the first build. Do not energize the dummy cartridge or suspend this prototype overhead.

**Open first** — inspect.html runs locally in a WebGL 2 browser. Drag to rotate, scroll to zoom, use the slider to separate the parts. sections.svg is a true longitudinal section generated from the model. sections.png is the supplied snapshot. Everything in stl/ is already oriented for slicing, with Z minimum at zero.

![Side by side section](sections.png)

## Round PCB and button clearance

The board keeps its four existing mounting holes and the flat edge at 35.5 mm from centre. The profile fits through the 102 mm keeper opening with 2 mm nominal radial clearance. The lid grows by 25 mm above the board, keeping the board at the same elevation over the cartridge. Neither speaker connector moves. The taller posts have tapered roots.

![Section through J2 pin 1 and the button](button-clearance.png)

The **3.5 mm gap** is a design allowance. Measure the installed button including its nut, terminals and wire exit, and the tallest solder joint on the back of the PCB. Route leads sideways and check their passage around the PCB and through the keeper before bonding the ring. In config.scad, changing button_depth also adjusts the posts and lid height. Recalculate fastener lengths after any change.

| Position in lid print coordinates | Bore | Assumed inside diameter × reach |
|---|---:|---:|
| Button (0, −43) | 16.3 | 22 × 26 |
| Vent (44, 0) | 12.3 | 19 × 12 |
| Bleed screw (23, −42) | 5.3 | 10 × 9 |
| Optional USB (−42, 0) | 20.3 | 25 × 24 |

Orange solids are clearance gauges in the assembly only. The offline viewer shows the standard lid. The separate USB lid omits J8 in the fit model. The PCB reference uses 194 component envelopes, estimated heights, connector plugs and 18 through-hole pin positions. Bare pads and exact wire shapes are omitted. Check microSD access with the lid removed.

## Choose a build

| Feature | A • internal | B • raised |
|---|---|---|
| Extra files | collar_A | collar_B and tower_B |
| Load path of carrier | Top flange rests on printed socket adapter | Top flange rests on extension above partition |
| Baffle face to roof | 409.8 | 506.2 |
| Overall with 45° reflector or trumpet | 504.8 | 601.2 |
| Overall with 60° reflector | 547.3 | 643.7 |
| Cartridge below supporting lip | 76.6 | 76.6 |
| Height added above pipe rim | 89.8 | 186.2 |

Dimensions assume 250 straight tube plus 60 socket, with the plate adding 10. Measure the actual lengths separately. Adding socket depth to a pipe sold by total length would double count it. Heights exclude external hardware. Neither complete build fits upright in a 420 mm box. Detach the cone and posts, and remove the upper module for storage. The baffle ears take more space than the bare pipe. Check actual packing before printing multiples.

A saves height. Its cartridge passes through the collar into the pipe. B places the entire cartridge above the socket, with a solid floor except for the cable gland and a 1.6 mm pressure passage. The tube volume is larger in B. Actual acoustic volume depends on the socket, driver, seal and internals. Do not assume the previous 1.9 L estimate.

## First four prints

Use the intended material, nozzle, perimeter settings and dimensional compensation for the samples. Remove elephant foot before measuring. PETG is suitable for the indoor mock-up. Consider ASA for exposed outer parts after validating shrinkage.

1. **fit_pipe** slips over the plain end. Start at 110.55 ID. Measure OD on two axes and at several heights. Adjust sleeve_clearance as a diameter difference. The external sleeve preserves the wall around the larger Dayton cutout.
2. **fit_socket** simulates the 109.8 OD plug and lead-in. Compare with the real factory plug. Confirm seal position, insertion depth, stop clearance and extraction force. The shoulder must seat without forcing the joint. Tune plug_d independently of the rigid socket_id.
3. **fit_cells** checks all 16 positions, tie holes and lead passages. Check with inert gauges of the largest wrapped diameter. The default bores are 19.1. The 5 + 11 pattern needs positive webs between bores. Changing diameter may also require changing inner_pitch, outer_pitch or carrier_d.
4. **fit_screws** has four holes in order of increasing diameter, 2.6 for PCB post tapping, 3.4 clearance, 4.1 M3 insert pilot and 5.6 M4 insert pilot. Match the pilots and depth to your hardware. Check the actual screw engagement in a sample.

## Shared lower assembly

- Print **one baffle**. The Faital version uses a 91.5 opening, 115.26 bolt circle and four M4 insert pilots at 45° increments. Verify basket, tabs, terminals and screw reach before installing inserts. The Dayton PC105-4 version has a 101.6 opening. Its bolt holes are intentionally absent until the real frame is measured. Transfer the mounting pattern from the driver or set dayton_pcd. Use gasket material cut to fit the flange and keep it clear of the moving surround.
- Dry fit the pipe down to the stop in the external sleeve. Two shallow grooves are reserved for sealant. Three 3.6 radial holes locate mechanical fasteners. Mark and drill only with the driver removed. Select fasteners to suit the measured pipe wall and clear the basket and leads. Validate the sealant on polypropylene. No adhesive bond strength is assumed.
- Print **grid** and install in the straight bore with its cable notch oriented to the speaker lead. Hold it with three small compliant bonded pads inside the pipe. The model leaves 0.6 radial allowance. Set its lower face at least 9 above the measured driver back. Keep the magnet vent open. Secure the fleece clear of the cartridge and moving parts. The grid has no built-in axial stop.
- Print **one cone and three matching posts**. Choose cone_45 + post_45, cone_60 + post_60, or cone_trumpet + post_trumpet. Angles are measured up from horizontal. The central tip sits 33 below the baffle face. Verify clearance with the driver's actual front projection. The hollow cone lies flat rim down. Check bridging near the tip and shallow trumpet slope. Add a brim to the tall posts. Both ends take M3 inserts. Screws pass through the baffle ears from the pipe side and through the cone ears from below. Allow roughly 4–5 thread engagement beyond the 10 and 4 thick ears, respectively.
- Optional **mic** tray goes between the baffle and one post, pointing outward. Replace that post with mic_post_45 (also used for trumpet) or mic_post_60 and allow 3 extra screw length. Use straps through the two slots. The 16 × 22 board is a placeholder. This is an open bench bracket without weather sealing.

## Shared cartridge

Use **bottom**, two **dummy_plate**, **carrier**, **top** and **knob**. These form a removable mechanical gauge. From bottom upwards stack the 4 bottom, 1.6 dummy contact board, 69.4 carrier, 1.6 dummy board and 4 flanged cover. Keep the asymmetric holes aligned. Trial fit four M3 through rods with washers and nuts, nominal 90–95 long. Use an M5 nylon through bolt at the centre for the extraction knob. Check head recess and actual stack before cutting to length. The knob is for extracting the cartridge only.

The mock-up assumes 65.4 cells and 4 total compressed contact height. Use spacers or gauges in place of springs for dry fit. Three 5.8 channels are reserved for leads. Route unterminated leads before adding connectors. The contact PCBs, insulation, per-cell protection, pack fuse, protection board, temperature sensor, wire bends and any positive retention for field use still need physical design and qualification. Do not use the mock-up plates as electrical contacts.

## Upper assembly

1. Print **collar_A** or **collar_B**. Both print upside down. Install tapered end down into the socket. For A, fit six M3 inserts from the flange top. For B, fit six M3 inserts in each end of **tower_B**. Attach the bottom of the tower to collar_B before inserting it in the socket. Use six recessed M3 screws from beneath, approximately 14 long, and a measured sealing washer or gasket. Check heads are flush.
2. For B, fit the lead grommet in the central 10 opening. There is 14 of routing space beneath the cartridge. Keep the separate pressure passage clear. Use a removable lead connection above the holder. A needs service slack through the cartridge. The top flange rests on the 102 throat. Check the gasket and external cable route before closing.
3. Print **lid** or **lid_usb** and **keeper**. Both lids have nominal 16.3 button, 12.3 membrane vent and 5.3 bleed screw holes. The standard lid has no USB opening. The optional USB version adds a 20.3 round feedthrough. Confirm nut diameters and threaded lengths first. Fit sealed hardware, backing nuts and O-rings. The bleed hole needs a removable sealed fastener, not a tapped plastic thread. Keep it open during insertion or extraction. Slow pressure equalization through the lid requires an open path through the cartridge. No IP rating or battery fault venting has been validated.
4. The board attaches beneath the roof to four integrated 32 mm posts with 2.6 pilot holes. Tap or use suitable polymer fasteners after coupon testing. Keep H1 nonmetallic and avoid routing wiring over the antenna. The populated top side faces into the cartridge space. Trial fit the XT30, speaker plug, microSD and panel wiring. The model includes simplified XT30, JST, coil and antenna envelopes. Keep vertical J8 and a remote USB receptacle mutually exclusive.
5. Bond the separate keeper ring concentrically in the lid. Set its cartridge-facing surface 4.2 above the lid mating plane, giving about 1 clearance above the flanged cover with the assumed 0.8 compressed gasket. Take up slack with thin compliant pads. Use a continuous seal on solid lands. On the tower check the narrow lands beside the weight-saving pockets. Fit six M3 screws on the 122 bolt circle. The 78 mm lid plus gasket needs about 83–84 mm under-head length for 4–5 mm engagement. Shim 85 mm screws with sealing washers and confirm no bottoming. The socket fit is for bench evaluation. Add independently qualified retention for any outdoor deployment.

## Editing and rebuilding without the OpenSCAD window

Edit **config.scad** with a text editor. No third-party OpenSCAD libraries or Python packages are needed. Rebuild.command runs in Terminal on macOS and uses the installed Intel OpenSCAD command line on Apple Silicon via Rosetta. This avoids the native Qt startup error seen here. It does not repair the GUI. The script requires Python 3 and a recent Manifold-enabled OpenSCAD. To select a different executable set OPENSCAD to its full path. The default Intel fallback assumes the universal Mac app is installed. On other platforms use the Python commands directly.

```sh
cd cad
python3 build.py fit_pipe fit_socket fit_cells fit_screws
./Rebuild.command
```

The checked-in board_data.scad snapshot is sufficient for standalone rebuilds. After updating the round board and its viewer export in this repository, run `python3 board_data.py` from cad before rebuilding. This reads the mount and body centres from docs/round/parts.json and pin centres from round/B.kicad_pcb. Recheck the height estimates, J14 offset, component counts and outline when the placement changes.

build.py alone regenerates every STL. verify.py evaluates the assembly intersections. preview.py creates sections.svg and button-clearance.svg. viewer.py rebuilds inspect.html. PNG refresh is optional and requires rsvg-convert. Leave Python assertions enabled. Use assembly.scad for an optional native preview with variant A, B or both, and section or explosion settings. print.scad selects one part by name. Changes to reflector_gap or contact_gap propagate to the dependent parts. Redo pilot checks if insert sizes change.

**Verification scope** • mesh-check.txt records dimensions, solid volume and triangle counts. The build checks positive volume, paired oriented edges, one connected shell and K1 bounds. fit-check.txt covers A/B × Faital/Dayton × 45/60/trumpet × standard/accessory builds. It measures the union of intersections between adjacent assembly groups after subtracting a 1 mm³ witness. It excludes intra-group checks, actual wiring, tolerances, material shrinkage and process validation. These are geometric tests, not load or acoustic tests.
