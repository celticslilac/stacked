-- Replace the value with the folder printed by step 002.
local folder = "stacked-dump-134649509355224-1796499292"

if not isfile(folder .. "/manifest.tsv") then
    warn("Manifest not found. Check the folder name from step 002.")
    return
end

local manifest = readfile(folder .. "/manifest.tsv")
local listed = 0
local missing = 0

for filename in manifest:gmatch("\n([^\t\r\n]+)\t") do
    listed += 1
    if not isfile(folder .. "/" .. filename) then
        missing += 1
        warn("Missing exported file:", filename)
    end
end

print(string.format("Exported files present: %d of %d", listed - missing, listed))
print("Dump folder:", folder)
-- Copy the entire folder from Real's workspace into develop/reference/decompiled/.
