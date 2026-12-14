"""Check the round PCB's power topology in a KiCad XML schematic export."""
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1])
nodes = {
    f"{node.get('ref')}.{node.get('pin')}": net.get('name')
    for net in root.findall('.//net') for node in net.findall('node')
}


def require(net, pads):
    for pin in pads.split():
        if nodes.get(pin) != net:
            raise SystemExit(f"{pin} expected {net}, found {nodes.get(pin)}")


require("VBUS", "J8.A4 J8.B4 J8.A9 J8.B9 J9.1 F1.1")
require("/Power/VBUS_F", "F1.2 D4.1 U13.1 U13.24 C96.1 R76.1 D12.2")
require("USB_CC1", "J8.A5 J9.3 U14.1")
require("USB_CC2", "J8.B5 J9.4 U14.2")
require("GND", "U14.3 U14.5 U14.11 J10.1 Q4.2 R79.2 R81.2 J14.2 R83.2")
require("I2C_SCL", "U4.25 U13.5 U14.8")
require("I2C_SDA", "U4.24 U13.6 U14.7")
require("/Power/BAT_RAW", "J10.2 Q3.1 Q3.2 Q3.3 U13.13 U13.14 C100.1")
require("/Power/VBAT", "Q3.5 Q3.6 Q3.7 Q3.8 Q3.9 L5.1 U7.7 D12.1")
require("/Power/VBOOST", "U7.5 D5.2")
require("VSYS", "D5.1 U1.17 U1.18 U1.31 U1.32 R74.1")
require("/Power/V_LOGIC", "L8.2 U13.15 U13.16 U8.1 U8.10 U8.11 R78.1")
require("/Power/CHG_SW", "L8.1 U13.19 U13.20 C99.2")
require("/Power/LOGIC_EN", "U8.12 R82.2 R83.1")
require("/Power/WAKE", "D12.3 R82.1")
require("/Power/REGN", "U13.22 R77.1 R80.1 C98.1")
require("/Power/PSEL", "R77.2 U13.2")
require("/Power/CHG_TS", "J14.1 R80.2 R81.1 U13.11")
require("NTC_PACK", "J13.6 R72.2")
require("CHG_ARM", "U4.11 R79.1 Q4.1")
require("/Power/CE_N", "Q4.3 R78.2 U13.9")
if not nodes['J4.1'].startswith('unconnected-'):
    raise SystemExit('Shield pin 1 must remain unconnected')
if {'PD_PG', '+5V'} & set(nodes.values()):
    raise SystemExit('Legacy power net present')
if any(root.find(f".//comp[@ref='{ref}']") is not None for ref in ('U5','U9','U10','U12')):
    raise SystemExit('Legacy power block present')
print('Round 5 V schematic power paths match the design intent.')
