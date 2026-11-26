--!nocheck
sett = {
    SaveProfiles = getgenv().saving or false
}
local FileDirectory = (shared.VapeDeveloper and 'privonyx' or 'onyx') or 'onyx'
local cloneref = cloneref or function(object: any)
    return object
end

local Players: Players = cloneref(game:GetService('Players'))
local LocalPlayer: LocalPlayer = Players.LocalPlayer
local StarterGui: StarterGui = cloneref(game:GetService("StarterGui"))

task.delay(LocalPlayer:GetNetworkPing(),function()
    if not isfolder(FileDirectory) then LocalPlayer:Kick('Reinstalling without the file directory..?\nPlease try again later.') end
    if sett.SaveProfiles then
        for _, folders in {`{FileDirectory}/assets`,`{FileDirectory}/libraries`,`{FileDirectory}/guis`,`{FileDirectory}/games`} do
            delfolder(folders)
        end
        for _, files in listfiles(`{FileDirectory}/profiles`) do
            if files:match("%d+%.txt$") then continue end
            delfile(files)
        end
        for _, files in listfiles(`{FileDirectory}`) do
            delfile(files)
        end
        StarterGui:SetCore("SendNotification", {
            Title = 'Reinstall Script',
            Text = 'Successfully deleted everything {expect profiles...} go back to the discord and rerun the script panel',
            Duration = 5
        })
    else
        local bindable = cloneref(Instance.new("BindableFunction"))
        StarterGui:SetCore("SendNotification", {
            Title = 'Reinstall Script',
            Text = 'Are you sure? You want to force reset everything {INCLUDING PROFILES}!',
            Duration = 20,
            Button1 = "Yes",
            Button2 = "No",
            Callback = bindable
        })
        function bindable.OnInvoke(response)
           if response and response == 'Yes' then
                delfolder(`{FileDirectory}`)
                StarterGui:SetCore("SendNotification", {
                    Title = 'Reinstall Script',
                    Text = 'Successfully deleted everything {including profiles...} go back to the discord and rerun the script panel',
                    Duration = 8
                })
            else
                StarterGui:SetCore("SendNotification", {
                    Title = 'Reinstall Script',
                    Text = 'Everything was saved!',
                    Duration = 3
                })
           end 
        end
        bindable:Destroy()
    end
end)