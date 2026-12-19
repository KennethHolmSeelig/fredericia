local fs=require("@lune/fs")
local roblox=require("@lune/roblox")
local root=""
local place=roblox.deserializePlace(fs.readFile(root.."Fredericia_Last_Light.rbxlx"))
assert(place.Workspace.LastLightWorld.Camp.Hearth.FeedPrompt)
assert(place.Workspace.LastLightWorld.CampSpawn.Duration==5)
assert(place.ReplicatedStorage.LastLight.Rules)
assert(place.StarterPlayer.StarterPlayerScripts.SurvivalHUD)
assert(place.ServerScriptService.SurvivalServer)
local scripts=0
for _,item in ipairs(place:GetDescendants()) do
    if item:IsA("LuaSourceContainer") then assert(#item.Source>0);scripts+=1 end
end
assert(scripts==6)
local binary=roblox.serializePlace(place)
fs.writeFile(root.."Fredericia_Last_Light.rbxl",binary)
local check=roblox.deserializePlace(binary)
assert(#check:GetDescendants()==#place:GetDescendants())
print("PASS: XML parsed; binary written and read back; "..scripts.." scripts; "..#binary.." bytes")
