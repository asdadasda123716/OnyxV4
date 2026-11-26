--!nocheck
local FileDirectory = (shared.VapeDeveloper and 'privonyx' or 'onyx') or 'onyx'
local Licence = {}
Licence.Key = access_key or '{TEMPLATE-KEY-69420}'

local cloneref = cloneref or function(object)
    return object
end
local isfile = isfile or function(file)
    local suc, res = pcall(function()
        return readfile(file)
    end)
    return suc and res
end

local HttpService = cloneref(game:GetService('HttpService'))
local EncodingService = cloneref(game:GetService('EncodingService'))

type ContentData = {
    sha: string,
    content: string,
    encoding: string,
    path: string
}

type Contents = {files: {ContentData}}
type GotContents = {Success: boolean, Data: Contents}

local CryptHash = (crypt and crypt.hash)
if not CryptHash then
    local hashlib = loadstring(game:HttpGet('https://onyxapi.jaxonsoryedontop76.workers.dev/download/src/libraries/hash.lua'))()
    hashlib = hashlib or { -- funny lell
        sha1 = function(message)
            local md5_K, md5_sha1_H = {}, {0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0}
            local common_W = {}
            local bit32_band = bit32.band
            local bit32_bor = bit32.bor
            local bit32_bxor = bit32.bxor
            local bit32_lshift = bit32.lshift
            local bit32_rshift = bit32.rshift
            local bit32_lrotate = bit32.lrotate
            local bit32_rrotate = bit32.rrotate
            local TWO56_POW_7 = 256 ^ 7
            local function sha1_feed_64(H, str, offs, size)
                local W = common_W
                local h1, h2, h3, h4, h5 = H[1], H[2], H[3], H[4], H[5]
                for pos = offs, offs + size - 1, 64 do
                    for j = 1, 16 do
                        pos = pos + 4
                        local a, b, c, d = string.byte(str, pos - 3, pos)
                        W[j] = ((a * 256 + b) * 256 + c) * 256 + d
                    end

                    for j = 17, 80 do
                        W[j] = bit32_lrotate(bit32_bxor(W[j - 3], W[j - 8], W[j - 14], W[j - 16]), 1)
                    end

                    local a, b, c, d, e = h1, h2, h3, h4, h5
                    for j = 1, 20 do
                        local z = bit32_lrotate(a, 5) + bit32_band(b, c) + bit32_band(-1 - b, d) + 0x5A827999 + W[j] + e
                        e = d
                        d = c
                        c = bit32_rrotate(b, 2)
                        b = a
                        a = z
                    end

                    for j = 21, 40 do
                        local z = bit32_lrotate(a, 5) + bit32_bxor(b, c, d) + 0x6ED9EBA1 + W[j] + e
                        e = d
                        d = c
                        c = bit32_rrotate(b, 2)
                        b = a
                        a = z
                    end

                    for j = 41, 60 do
                        local z = bit32_lrotate(a, 5) + bit32_band(d, c) + bit32_band(b, bit32_bxor(d, c)) + 0x8F1BBCDC + W[j] + e 
                        e = d
                        d = c
                        c = bit32_rrotate(b, 2)
                        b = a
                        a = z
                    end

                    for j = 61, 80 do
                        local z = bit32_lrotate(a, 5) + bit32_bxor(b, c, d) + 0xCA62C1D6 + W[j] + e
                        e = d
                        d = c
                        c = bit32_rrotate(b, 2)
                        b = a
                        a = z
                    end

                    h1 = (a + h1) % 4294967296
                    h2 = (b + h2) % 4294967296
                    h3 = (c + h3) % 4294967296
                    h4 = (d + h4) % 4294967296
                    h5 = (e + h5) % 4294967296
                end

                H[1], H[2], H[3], H[4], H[5] = h1, h2, h3, h4, h5
            end
            local H, length, tail = table.pack(table.unpack(md5_sha1_H)), 0, ""
            local function partial(message_part)
                if message_part then
                    local partLength = #message_part
                    if tail then
                        length = length + partLength
                        local offs = 0
                        if tail ~= "" and #tail + partLength >= 64 then
                            offs = 64 - #tail
                            sha1_feed_64(H, tail .. string.sub(message_part, 1, offs), 0, 64)
                            tail = ""
                        end

                        local size = partLength - offs
                        local size_tail = size % 64
                        sha1_feed_64(H, message_part, offs, size - size_tail)
                        tail = tail .. string.sub(message_part, partLength + 1 - size_tail)
                        return partial
                    else
                        error("Adding more chunks is not allowed after receiving the result", 2)
                    end
                else
                    if tail then
                        local final_blocks = table.create(10)
                        final_blocks[1] = tail
                        final_blocks[2] = "\128"
                        final_blocks[3] = string.rep("\0", (-9 - length) % 64 + 1)
                        tail = nil
                        length = length * (8 / TWO56_POW_7)
                        for j = 4, 10 do
                            length = length % 1 * 256
                            final_blocks[j] = string.char(math.floor(length))
                        end

                        final_blocks = table.concat(final_blocks)
                        sha1_feed_64(H, final_blocks, 0, #final_blocks)
                        for j = 1, 5 do
                            H[j] = string.format("%08x", H[j] % 4294967296)
                        end

                        H = table.concat(H)
                    end

                    return H
                end
            end
            if message then
                return partial(message)()
            else
                return partial
            end
        end
    }
    CryptHash = hashlib.sha1
end

local function FetchGithubContents(Path): GotContents
    local Success, Result = pcall(function()
        return game:HttpGet('https://onyxapi.jaxonsoryedontop76.workers.dev/contents/src')
    end)

    if Success then
        local SuccessfulJSONDecode, JSON = pcall(HttpService.JSONDecode, HttpService, Result)
        return {
            Success = SuccessfulJSONDecode,
            Data = JSON
        }
    end

    return {
        Success = false,
        Data = Result
    }
end

function DownloadAsset(filedata: ContentData): ()
    if filedata.encoding == 'base64' then
        filedata.content = buffer.tostring(EncodingService:Base64Decode(buffer.fromstring(filedata.content)))
    end
    writefile(`{FileDirectory}/{filedata.path:gsub("src/", "")}`, filedata.content)
end

function FetchCurrentSHA(path)
    local FilePath = `{FileDirectory}/{path:gsub("src/","")}`
    local FileContents = (isfile(FilePath) and readfile(FilePath))

    if FileContents then
        return CryptHash(`blob {#FileContents}\0{FileContents}`, 'sha1')
    end
    
    return ""
end

function DownloadAssets(Contents: GotContents, NewUser: boolean): boolean
    if Contents.Success then
        for i, v in Contents.Data.files do
            if not NewUser and v.path:find('/profiles/') then
                continue
            end
            local currentSHA = FetchCurrentSHA(v.path)
            if currentSHA ~= v.sha then
                DownloadAsset(v)
            end
        end
    end
    
    return Contents.Success
end

local function wipeFolder(path)
	if not isfolder(path) then return end
	for _, file in listfiles(path) do
		if file:find('loader') then continue end
		if isfile(file) and select(1, readfile(file):find('--This watermark is used to delete the file if its cached, remove it to make the file persist after vape updates.')) == 1 then
			delfile(file)
		end
	end
end

for _, folders in {FileDirectory, `{FileDirectory}/profiles`, `{FileDirectory}/games`, `{FileDirectory}/assets`,`{FileDirectory}/libraries`,`{FileDirectory}/guis`} do
    if not isfolder(folders) then
        makefolder(folders)
    end
end

if not shared.VapeDeveloper then
    local commit = Licence.Commit
    if not commit then
        local suc, res = pcall(function()
            return game:HttpGet('https://onyxapi.jaxonsoryedontop76.workers.dev/commit')
        end)
        if suc then
            local SuccessJSON, JSON = pcall(HttpService.JSONDecode, HttpService, res)
            if SuccessJSON then
                commit = JSON.sha
            end
        end
    end
	commit = string.sub(commit, 1, 7)
    local CommitPath = `{FileDirectory}/profiles/commit.txt`
    local CurrentCommit = isfile(CommitPath) and readfile(CommitPath) or "main"
    local SavedCommit = isfile(CommitPath) and readfile(CommitPath) or ""
    if commit ~= CurrentCommit then
        wipeFolder(FileDirectory)
        wipeFolder(`{FileDirectory}/games`)
        wipeFolder(`{FileDirectory}/guis`)
        wipeFolder(`{FileDirectory}/libraries`)
        shared.updated = true
    end
    local NewUser = not isfile(`{FileDirectory}/profiles/commit.txt`) or #listfiles(`{FileDirectory}`) < 7
    if NewUser or SavedCommit ~= commit then
        local Contents = FetchGithubContents()
        local suc = DownloadAssets(Contents, NewUser)

        if suc and commit then
            print(`updated to {commit}`)
            writefile(CommitPath, commit)
        else
            warn(`failed to update to {commit}`)
        end
    end
end

if not pcall(function()
    return loadstring(readfile(`{FileDirectory}/main.lua`), 'main')(Licence)
end) then
    writefile(`{FileDirectory}/profiles/commit.txt`, "main")
    loadstring(game:HttpGet('https://onyxapi.jaxonsoryedontop76.workers.dev/script?key={Licence.Key}'))
end