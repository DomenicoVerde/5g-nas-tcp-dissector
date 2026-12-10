--[[
	A simple yet useful Wireshark Lua dissector for 5G NAS over TCP (Ref. 3GPP TS 24 502 v19.4.0)
	Copyright (C) 2026 Domenico Verde (verde@romars.tech)
]]

local nas_tcp = Proto("tcp-nas-5g", "5G NAS Message Envelope (TS 24 502)")
local F = nas_tcp.fields
F.len = ProtoField.uint16("nas5g_tcp.length", "Length")
 
local nas_5gs = Dissector.get("nas-5gs")
 
function nas_tcp.dissector(tvb, pinfo, tree)
	-- Decoding 5G NAS messages over TCP, Section 8.2
	local len = tvb:len()

	-- Ask TCP to resemble partial NAS messages over more TCP packets, Section 8.2.2
	if len < 2 then
		pinfo.desegment_offset = 0
		pinfo.desegment_len = DESEGMENT_ONE_MORE_SEGMENT
		return len
	end

	local mlen = tvb(0, 2):uint()
	if len - 2 < mlen then
		pinfo.desegment_offset = 0
		pinfo.desegment_len = mlen + 2 - len
		return len
	end

	-- NAS message envelope: Length (2 octets) and NAS message, Section 9.4
	pinfo.cols.protocol = "TCP"
	local st = tree:add(nas_tcp, tvb())
	st:add(F.len, tvb(0, 2))
	if mlen > 0 then
		pcall(nas_5gs.call, nas_5gs, tvb(2, mlen):tvb(), pinfo, tree)
	end

	-- Sanity check: unknown data after the NAS message
	if len > 2 + mlen then
		st:add(tvb(2 + mlen), "[Unexpected data after NAS message]")
	end
	return len
end
 
DissectorTable.get("tcp.port"):add_for_decode_as(nas_tcp)

