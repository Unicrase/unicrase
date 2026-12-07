-- Enkaisy v4.9.0 — fail-closed bootstrap for the reviewed release payload.
-- The location may move, but only the exact SHA-256-pinned payload is executed.
local URL = "https://raw.githubusercontent.com/Unicrase/unicrase/arena/28748f86-unicrase/loadstring.lua"
local EXPECTED_SHA256 = "58bfba430790bcf9123080c2913028b22c6dcc4b3b92ed6c093e35c393f02dff"
local EXPECTED_LENGTH = 494059 -- updated by release test if source size changes

local function sha256(message)
	if type(bit32) ~= "table" then return nil end
	local band, bxor, bnot = bit32.band, bit32.bxor, bit32.bnot
	local rshift, rrotate = bit32.rshift, bit32.rrotate
	local K = {
		0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
		0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
		0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
		0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
		0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
		0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
		0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
		0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2,
	}
	local H = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
	local bitLength = #message * 8
	local data = message .. string.char(0x80)
	local pad = (56 - (#data % 64)) % 64
	data = data .. string.rep("\0", pad)
	local high, low = math.floor(bitLength / 4294967296), bitLength % 4294967296
	local function word(n)
		return string.char(math.floor(n / 16777216) % 256, math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
	end
	data = data .. word(high) .. word(low)
	for offset = 1, #data, 64 do
		local W = {}
		for i = 0, 15 do
			local a,b,c,d = data:byte(offset + i*4, offset + i*4 + 3)
			W[i] = a*16777216 + b*65536 + c*256 + d
		end
		for i = 16, 63 do
			local x,y = W[i-15], W[i-2]
			local s0 = bxor(rrotate(x,7), rrotate(x,18), rshift(x,3))
			local s1 = bxor(rrotate(y,17), rrotate(y,19), rshift(y,10))
			W[i] = (W[i-16] + s0 + W[i-7] + s1) % 4294967296
		end
		local a,b,c,d,e,f,g,h = table.unpack(H)
		for i = 0, 63 do
			local S1 = bxor(rrotate(e,6), rrotate(e,11), rrotate(e,25))
			local ch = bxor(band(e,f), band(bnot(e),g))
			local t1 = (h + S1 + ch + K[i+1] + W[i]) % 4294967296
			local S0 = bxor(rrotate(a,2), rrotate(a,13), rrotate(a,22))
			local maj = bxor(band(a,b), band(a,c), band(b,c))
			local t2 = (S0 + maj) % 4294967296
			h,g,f,e,d,c,b,a = g,f,e,(d+t1)%4294967296,c,b,a,(t1+t2)%4294967296
		end
		local v = {a,b,c,d,e,f,g,h}
		for i = 1, 8 do H[i] = (H[i] + v[i]) % 4294967296 end
	end
	local out = {}
	for i = 1, 8 do out[i] = string.format("%08x", H[i]) end
	return table.concat(out)
end

local src
local ok, result = pcall(function() return game:HttpGet(URL) end)
if ok and type(result) == "string" then src = result end
if not src then
	local requestFn
	pcall(function()
		requestFn = (type(syn) == "table" and syn.request) or (type(http) == "table" and http.request) or http_request or request
	end)
	if type(requestFn) == "function" then
		local good, response = pcall(requestFn, {Url = URL, Method = "GET"})
		if good and type(response) == "table" then src = response.Body or response.body end
	end
end
if type(src) ~= "string" then
	warn("[Enkaisy] download failed; no code was executed")
	return
end
if #src ~= EXPECTED_LENGTH then
	warn("[Enkaisy] release size mismatch; no code was executed")
	return
end
local okHash, digest = pcall(sha256, src)
if not okHash or digest ~= EXPECTED_SHA256 then
	warn("[Enkaisy] SHA-256 verification failed (or SHA support unavailable); no code was executed")
	return
end
if type(loadstring) ~= "function" then
	warn("[Enkaisy] loadstring is unavailable; no code was executed")
	return
end
local fn, err = loadstring(src, "Enkaisy_v4.9.lua")
if type(fn) ~= "function" then
	warn("[Enkaisy] verified release did not compile: " .. tostring(err))
	return
end
print("[Enkaisy] verified v4.9.0 release; starting")
local ran, runErr = pcall(fn)
if not ran then warn("[Enkaisy] startup failed: " .. tostring(runErr)) end
