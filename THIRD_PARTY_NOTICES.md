# Third-party notices

## WhatCable

usbpower ports logic from [WhatCable](https://github.com/darrylmorley/whatcable)
(commit `b391f81`). It copies no source files. These parts of `usbpower` follow WhatCable's code:

- `charge_state()`: the order of the charge-state chain (input inhibited, charger
  present and able, battery full, `CHNC` reason bits), from
  `Sources/WhatCableCore/Power/BatteryChargeState.swift`.
- `_SMCParam` and `smc_keys()`: the AppleSMC user-client struct layout and the
  two-step key read, from `Sources/WhatCableDarwinBackend/Reading/SMCPowerReader.swift`.
- `Watcher`: the rule that only a rise in a port's fault counters during one
  connection matters, from `Sources/WhatCableCore/Port/ConnectionDiagnostic.swift`
  and `Sources/WhatCable/ConnectionFaultTracker.swift`.
- `mac_limit()` / `phone_limit()`: the bottleneck idea from
  `Sources/WhatCableCore/Power/ChargingDiagnostic.swift`.

At run time usbpower also calls the WhatCable CLI that the user installed. It doesn't
ship WhatCable or its bundled database.

WhatCable's licence (the MIT part of its `LICENSE` file), reproduced verbatim:

    MIT License
    
    Copyright (c) 2026 Darryl Morley
    
    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:
    
    The above copyright notice and this permission notice shall be included in
    all copies or substantial portions of the Software.
    
    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
    THE SOFTWARE.
