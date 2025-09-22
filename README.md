# Railway Control Box

A parametric 3D printable control box system designed for model railway applications, featuring both traditional control panels and innovative marquetry-style track layout displays.

## ⚠️ Work in Progress

**This project is currently under active development. Not all features may work as expected, and the code may contain bugs or incomplete functionality. Use at your own risk and expect ongoing changes.**

## Project Overview

This repository contains two main components:

1. **Control Box** - Traditional railway control panel with switches, LEDs, and connectors
2. **Track Layout Display** - Marquetry-style schematic display with removable track pieces

## Features

### Control Box (`src/control-box.scad`)
- Parametric box with removable lid
- Integrated holes for 3mm, 5mm, and 8mm components (LEDs, switches, push buttons)
- DB25 D-sub connector cutout for professional connections
- Optional angled lid for improved ergonomics
- Fully customizable dimensions

### Track Layout Display (`src/track-display.scad`)
- Grid-based track layout system
- Marquetry-style design with separate colored pieces
- Multiple track types: straights, turnouts, curves, crossovers, diagonal connectors
- LED integration for route indication
- Veroboard-compatible LED positioning (2.54mm pitch)
- Easy reconfiguration of track layouts

## Track Piece Types

- **S** - Straight sections
- **LT/RT** - Left/Right hand turnouts (points)
- **LC/RC** - Left/Right curves
- **X** - Crossover junctions
- **DL/DR** - Diagonal connectors for complex junctions

## Requirements

- **OpenSCAD** 2019.05 or later
- **3D Printer** capable of printing separate colors
- **Filament** in contrasting colors for marquetry effect

## Quick Start

1. Download the `.scad` files from the `src/` folder
2. Open in OpenSCAD
3. Modify the parameters at the top of each file for your needs
4. Export as STL for 3D printing
5. Print main components in one color, track pieces in another

## LED Integration (Track Display)

The track display includes provisions for 3mm LEDs mounted on Veroboard underneath:
- LED holes positioned on 2.54mm grid
- Route indication capability
- Turnouts have dual LEDs for main/branch indication
- Crossovers include multiple LEDs for complex routing

## Known Limitations

- LED positioning may require fine-tuning for specific layouts
- Some advanced features are experimental
- Documentation is incomplete
- Testing has been limited to specific configurations

## File Organization

```
src/
├── control-box.scad          # Main control box with switches/LEDs
└── track-display.scad        # Marquetry track layout system

examples/                     # Example configurations (to be added)
docs/                        # Documentation (to be added)  
images/                      # Photos of printed examples
```

## Contributing

This project is in early development. If you encounter issues or have suggestions:
- Test thoroughly before using in critical applications
- Document any problems you find
- Consider contributing improvements via pull requests

## License

This work is licensed under a Creative Commons Attribution-NonCommercial 4.0 International License.

You are free to:
- Share — copy and redistribute the material in any medium or format
- Adapt — remix, transform, and build upon the material

Under the following terms:
- Attribution — You must give appropriate credit
- NonCommercial — You may not use the material for commercial purposes

For commercial use, please contact the author.

## Disclaimer

This software is provided "as is" without warranty. The author is not responsible for any damage to equipment, materials, or projects resulting from the use of this code. Always test prints with non-critical materials first.

---

**Status**: Active Development | **Last Updated**: September 2024 | **Version**: 1.0-alpha