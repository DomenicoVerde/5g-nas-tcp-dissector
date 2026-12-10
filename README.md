# 5G NAS over TCP Lua Dissector
 
A simple yet useful Wireshark Lua dissector for 5G NAS messages transported over TCP (Ref. 3GPP TS 24.502 V19.4.0).
 
## Overview
 
In 5G non-3GPP access, once the UE has been authenticated with EAP-5G, NAS messages between the UE and the N3IWF (untrusted access) or the TNGF (trusted access) are carried over a TCP connection within the signalling IPsec SA, as defined in [3GPP TS 24.502](https://portal.3gpp.org/desktopmodules/Specifications/SpecificationDetails.aspx?specificationId=3371). Each NAS message is framed in a *NAS message envelope* (clause 9.4): a 2-octet length followed by the NAS message.
 
Wireshark ships no native dissector for 5G NAS over TCP, so these packets normally show up only as generic TCP payload. This dissector decodes the NAS message envelope and delegates the NAS message to Wireshark's built-in dissector for full 5G NAS decoding.
 
## Features
 
- Decodes the NAS message envelope (Length and NAS message).
- Reassembles partial NAS messages split over multiple TCP segments.
- Invokes Wireshark's `nas-5gs` dissector to decode the encapsulated 5G NAS message in TCP.
 
## Installation
 
1. Copy `tcp-nas-5g.lua` into your Wireshark personal (or global) Lua plugins folder:
 
   | OS | Path |
   |---|---|
   | Linux (per-user) | `~/.local/lib/wireshark/plugins/` |
   | Linux (system-wide, Ubuntu/Debian) | `/usr/lib/x86_64-linux-gnu/wireshark/plugins/` |
   | macOS | `~/.config/wireshark/plugins/` |
   | Windows | `%APPDATA%\Wireshark\plugins\` |
 
   (You can check the exact plugin folder for your system under *Help > About Wireshark > Folders* in the Wireshark UI.)
 
2. Restart Wireshark, or reload Lua plugins via *Analyze > Reload Lua Plugins* (Ctrl+Shift+L).
 
## Usage
 
5G NAS over TCP has no well-known port: the N3IWF assigns it dynamically and signals it to the UE during IKEv2 (via the NAS_TCP_PORT Notify payload of the IKE_AUTH response). For this reason the dissector is not bound to any default port. 

To decode NAS over TCP:
 
1. Select a packet of a TCP connection.
2. Open *Analyze > Decode As…*.
3. Add an entry for the NAS TCP port of the N3IWF/TNGF and select **TCP-NAS-5G** as the protocol.
4. Press **Save** to keep the setting for future captures.
 
### Display filters
 
| Filter | Meaning |
|---|---|
| `tcp-nas-5g` | All NAS messages over TCP |
| `tcp-nas-5g.length > 100` | NAS messages longer than 100 octets |
 
## License
 
Distributed under the MIT License — see [LICENSE](LICENSE).
 
## Contributing
 
Bug reports and pull requests are welcome.
 

