-- Run in the same session. Copy the printed folder name for step 003.
local folder = string.format("stacked-dump-%s-%s", game.PlaceId, os.time())
local manifest = {
    "file\tclass\tinstance_path\tstatus",
}

local function clean(value)
    return (tostring(value):gsub("[\t\r\n]", " "))
end

local scripts = getscripts()
local exported = 0

for index, instance in ipairs(scripts) do
    local path = instance:GetFullName()
    local class = instance.ClassName
    local safeName = instance.Name:gsub("[^%w_-]", "_"):sub(1, 60)
    local filename = string.format("%04d-%s.luau", index, safeName)
    local ok, source = pcall(decompile, instance)
    local savedFile = ""
    local status

    if not ok then
        status = "decompile error: " .. clean(source)
    elseif type(source) ~= "string" or source == "" then
        status = "no source returned"
    else
        local saved, err = pcall(writefile, folder .. "/" .. filename, source)
        if saved then
            savedFile = filename
            status = "exported"
            exported += 1
        else
            status = "write error: " .. clean(err)
        end
    end

    table.insert(manifest, table.concat({savedFile, class, clean(path), status}, "\t"))
end

writefile(folder .. "/manifest.tsv", table.concat(manifest, "\n") .. "\n")
print(string.format("Exported %d of %d candidates", exported, #scripts))
print("Dump folder:", folder)
