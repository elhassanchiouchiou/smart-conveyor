# SMART-CONVEYOR
FPGA-based automated sorting and industrial SCADA prototype by Hassan (@elhassanchiouchiou).

## Public demonstration
Open `index.html` through GitHub Pages. The public mode uses synthetic data and does not control any hardware. Start, introduce a product, select quality and activate Exit; or wait 15 running seconds to simulate a jam.

## Local live supervision
Keep the existing V0.3 FPGA and `scada.py`. Replace only the HTML next to `scada.py`. Install pyserial and run `python scada.py --port COM8 --http 8000`, then open http://127.0.0.1:8000. The UI automatically selects LIVE on localhost.

## Architecture
Nexys 4 DDR / Artix-7 → Verilog FSM, sorting and counters → USB UART 115200 → Python HTTP API → web SCADA. Physical motor and products are simulated; local control remains in FPGA.

## Observed result
9 total simulated products, 7 conforming, 2 rejected, quality 77.8% (observed local dashboard). This is a functional demonstration, not an industrial validation. OEE uses connected monitoring time as planned time and requires a user-defined ideal cycle; it is experimental. Emergency stop is not safety-certified. Sequence and parcel animation are inferred illustrations.

## Repository layout
- index.html: public demo / local UI
- FPGA/: upload your tested Verilog and XDC files
- Backend/: upload your tested Python server and a copy of index.html for local operation
