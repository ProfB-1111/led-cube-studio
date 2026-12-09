# LED Cube Studio · 8×8×8 LED cube

An 8×8×8 blue LED cube with its own firmware, a browser app for designing animations,
streaming them live and flashing them to the cube, a shared online gallery, and the
3D-printed tools, base and controller enclosure used to build it.

**App:** <https://profb-1111.github.io/led-cube-studio/> · **Start page (QR target):**
<https://profb-1111.github.io/led-cube-studio/start/> · Chrome or Edge on a computer to connect.

## Information sheets

| # | Sheet | Covers |
|---|---|---|
| 01 | [System overview](docs/01_System_Overview_V1.md) | Block diagram, main parts, how the cube is driven |
| 02 | [Building the cube](docs/02_Building_the_Cube_V1.md) | Bending jig, layer template, anode bender, corner towers, base |
| 03 | [Controller board modification](docs/03_Controller_Board_Modification_V1.md) | Common-cathode fix: AOSD32334C swap, diode flip, checks |
| 04 | [Wiring map](docs/04_Wiring_Map_V1.md) | Ribbon pins ↔ 595 outputs ↔ cube x/y/z, calibration result |
| 05 | [Firmware and protocol](docs/05_Firmware_and_Protocol_V1.md) | Player V2, flash layout, serial commands, building, flashing |
| 06 | [External control: FPGA / ESP32](docs/06_External_Control_FPGA_ESP32_V1.md) | Driving the cube without the Studio, wiring, example code, lab ideas |
| 07 | [Cube Studio and gallery](docs/07_Cube_Studio_and_Gallery_V1.md) | Studio features, admin page, gallery backend setup, QR sign |
| 08 | [Controller enclosure](docs/08_Controller_Enclosure_V1.md) | Features, print files and orientation, screws, assembly |
| 09 | [Future custom PCB](docs/09_Future_Custom_PCB_V1.md) | Requirements for an ESP32-based controller |

## Repository

| Path | Content |
|---|---|
| `index.html` | Cube Studio (GitHub Pages serves this) |
| `admin.html` | Admin page: calibration, gallery delete, firmware tools |
| `start/` | Start page for the QR code |
| `backend/` | Google Apps Script gallery backend |
| `firmware/` | Player V2 firmware (C + hex), hardware test |
| `cad/build-tools/` | Cube building jigs (OpenSCAD + STL) |
| `cad/cube-base/` | Cube base with ribbon lock headers |
| `cad/controller-enclosure/` | Controller PCB enclosure, current print set, fit-test coupons |
| `cad/qr-sign/` | Two-colour QR sign |
| `docs/` | Information sheets |

## Quick start

1. Plug the cube's USB adapter into a computer and open the app in Chrome or Edge.
2. **Cube → Add port… → Connect**, turn on **Live**, and design in **Draw** or **Animations**.
3. **Flash to cube** stores the animation in the cube; it then plays without a computer.

Hosting your own copy (GitHub Pages + gallery backend): sheet 07.
