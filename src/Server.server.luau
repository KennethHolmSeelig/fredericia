local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Tween=game:GetService("TweenService")
local shared=RS:WaitForChild("LastLight")
local C=require(shared:WaitForChild("Config"))
local R=require(shared:WaitForChild("Rules"))
local Map=require(shared:WaitForChild("MapData"))
local state=shared:WaitForChild("State")
local feedback=shared:WaitForChild("Feedback")
local world=workspace:WaitForChild("LastLightWorld")
local hearth=world.Camp.Hearth
local spawn=world.CampSpawn
local enemyFolder=Instance.new("Folder")
enemyFolder.Name="Moatwardens";enemyFolder.Parent=world
workspace.Terrain:FillBlock(CFrame.new(0,-8,0),Vector3.new(1000,12,1000),Enum.Material.Water)
for _,p in ipairs(world.WaterPreview:GetDescendants()) do if p:IsA("BasePart") then p.Transparency=1 end end
Players.RespawnTime=3
local phase,night,fuel="Waiting",1,C.StartingFuel
local phaseEnd,cold,round=0,0,0
local records,caches,enemies,ring={},{},{},{}
local lightingTween
local function body(player)
    local char=player.Character
    if not char then return nil,nil end
    return char:FindFirstChild("HumanoidRootPart"),char:FindFirstChildOfClass("Humanoid")
end
local function distance(a,b) return Vector3.new(a.X-b.X,0,a.Z-b.Z).Magnitude end
local function inside(p) return R.inside(p.X,p.Z,Map.Protected) end
local function tell(player,message,kind) if player.Parent==Players then feedback:FireClient(player,message,kind or "info") end end
local function all(message,kind) feedback:FireAllClients(message,kind or "info") end
local function wood(player,value)
    if not records[player] then return end
    records[player].wood=math.clamp(value,0,C.BackpackCapacity)
    player:SetAttribute("Wood",records[player].wood)
end
local function publish()
    state:SetAttribute("Phase",phase);state:SetAttribute("Night",night)
    state:SetAttribute("Fuel",math.floor(fuel*10)/10)
    state:SetAttribute("TimeLeft",math.max(0,math.ceil(phaseEnd-workspace:GetServerTimeNow())))
    state:SetAttribute("ColdSeconds",math.max(0,math.ceil(C.ExtinguishedGrace-cold)))
    state:SetAttribute("Round",round)
end
local function part(parent,name,size,color,shape)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=color
    p.Shape=shape or Enum.PartType.Block;p.Material=Enum.Material.SmoothPlastic
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CastShadow=false;p.Parent=parent
    return p
end
for i=1,36 do
    local p=part(world.Camp,"WarmthEdge",Vector3.new(0.65,0.12,0.65),Color3.fromRGB(255,190,94),Enum.PartType.Ball)
    p.Material=Enum.Material.Neon;ring[i]=p
end
local function fire()
    local radius=fuel>0 and 14+13*fuel/C.MaxFuel or 0
    hearth.Flame.Enabled=fuel>0;hearth.Flame.Size=3+4*fuel/C.MaxFuel
    hearth.FireLight.Enabled=fuel>0;hearth.FireLight.Range=radius*2
    hearth.FireLight.Brightness=1.2+2.5*fuel/C.MaxFuel
    hearth.Color=fuel>0 and Color3.fromRGB(255,125,45) or Color3.fromRGB(56,49,48)
    for i,p in ipairs(ring) do
        local a=i/#ring*math.pi*2;p.Position=Vector3.new(math.cos(a)*radius,0.6,math.sin(a)*radius)
        p.Transparency=fuel<=0 and 1 or (phase=="Night" and 0.2 or 0.65)
    end
end
local function restore(cache)
    cache.remaining=cache.yield;cache.nextTime=0;cache.prompt.Enabled=true
    cache.prompt.ObjectText="Timber cache | +"..cache.remaining.." wood"
    for p,t in pairs(cache.parts) do p.Transparency=t end
end
local function permitted(player,prompt,position)
    local rec=records[player];local root,hum=body(player)
    if not rec or not root or not hum then return false end
    local now=os.clock()
    if not R.canInteract(phase,rec.lives,hum.Health,(root.Position-position).Magnitude,prompt.Enabled,now,rec.lastAction,C) then return false end
    rec.lastAction=now;return true
end
for _,model in ipairs(world.Supplies:GetChildren()) do
    local log=model:FindFirstChild("GatherLog")
    if log then
        local prompt=log.GatherPrompt;prompt.HoldDuration=C.HarvestSeconds
        local cache={prompt=prompt,yield=log.Yield.Value,regrow=log.Regrow.Value,remaining=0,nextTime=0,parts={}}
        for _,p in ipairs(model:GetChildren()) do
            if p:IsA("BasePart") and (p.Name=="GatherLog" or p.Name=="LogEnd") then cache.parts[p]=p.Transparency end
        end
        table.insert(caches,cache);restore(cache)
        prompt.Triggered:Connect(function(player)
            if not permitted(player,prompt,log.Position) or cache.remaining<=0 then return end
            local nextWood,left,gain=R.harvest(records[player].wood,cache.remaining,C)
            if gain==0 then tell(player,"Your backpack is full. Bring timber to Axeltorv.","warning");return end
            wood(player,nextWood);cache.remaining=left;records[player].gathered.Value+=gain
            tell(player,"+"..gain.." wood","gather")
            if left==0 then
                prompt.Enabled=false;cache.nextTime=os.clock()+cache.regrow
                for p in pairs(cache.parts) do p.Transparency=0.87 end
            else prompt.ObjectText="Timber cache | +"..left.." wood" end
        end)
    end
end
hearth.FeedPrompt.Triggered:Connect(function(player)
    if not permitted(player,hearth.FeedPrompt,hearth.Position) then return end
    local f,w,ok=R.feed(fuel,records[player].wood,C)
    if not ok then tell(player,records[player].wood<1 and "Find a golden timber marker first." or "The fire is already full.","warning");return end
    fuel=f;wood(player,w);cold=0;tell(player,"The fire is fed.","fire");fire();publish()
end)
local function clearEnemies() enemyFolder:ClearAllChildren();table.clear(enemies) end
local function monster(index)
    local m=Instance.new("Model");m.Name="Moatwarden";m.Parent=enemyFolder
    local core=part(m,"Body",Vector3.new(5.2,7.2,4.8),Color3.fromRGB(43,35,46),Enum.PartType.Ball)
    core.CFrame=CFrame.new();m.PrimaryPart=core
    for side=-1,1,2 do
        local eye=part(m,"Eye",Vector3.new(0.6,0.6,0.3),Color3.fromRGB(255,87,67),Enum.PartType.Ball)
        eye.Material=Enum.Material.Neon;eye.CFrame=CFrame.new(side*1.05,1.2,-2.25)
        local horn=part(m,"Horn",Vector3.new(0.9,3.2,1.1),core.Color)
        horn.CFrame=CFrame.new(side*1.75,4.1,0)*CFrame.Angles(0,0,-side*0.3)
    end
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,81,60);light.Range=8;light.Brightness=0.8;light.Parent=core
    local a=Map.Patrols[(index-1)%#Map.Patrols+1]
    local pos=Vector3.new(a[1]-math.floor((index-1)/#Map.Patrols)*9,5,a[2]-6)
    m:PivotTo(CFrame.new(pos));table.insert(enemies,{model=m,pos=pos,anchor=pos,seed=index})
end
local function setPhase(nextPhase)
    phase=nextPhase;phaseEnd=workspace:GetServerTimeNow()+R.duration(phase,C);clearEnemies()
    local dark=phase=="Night"
    if lightingTween then lightingTween:Cancel() end
    lightingTween=Tween:Create(Lighting,TweenInfo.new(3),{
        ClockTime=dark and 0.4 or 14.5,Brightness=dark and 1 or 2.5,
        Ambient=dark and Color3.fromRGB(49,58,84) or Color3.fromRGB(116,128,120),
        OutdoorAmbient=dark and Color3.fromRGB(70,82,110) or Color3.fromRGB(135,145,137),
        FogColor=dark and Color3.fromRGB(27,38,59) or Color3.fromRGB(164,191,181),FogEnd=dark and 340 or 900,
    });lightingTween:Play()
    if R.active(phase) then
        local count=dark and math.min(C.MaxShadows,5+night+math.max(0,#Players:GetPlayers()-1)) or #Map.Patrols
        for i=1,count do monster(i) end
        all(dark and "Night "..night..": the moatwardens are hunting outside the walls." or "Day "..night..": find timber. Richer caches wait beyond the moat.",dark and "night" or "day")
    end
    fire();publish()
end
local function character(player,char)
    local hum=char:WaitForChild("Humanoid",10);local root=char:WaitForChild("HumanoidRootPart",10)
    local rec=records[player];if not hum or not root or not rec then return end
    hum.WalkSpeed=C.WalkSpeed;rec.protectedUntil=os.clock()+C.SpawnProtectionSeconds
    if rec.lives<=0 then
        local shield=Instance.new("ForceField");shield.Visible=false;shield.Parent=char
        for _,p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then p.Transparency=math.max(p.Transparency,0.55) end end
    end
    hum.Died:Connect(function()
        local current=records[player]
        if player.Character~=char or not R.active(phase) or not current or current.lives<=0 then return end
        current.lives-=1;wood(player,0);player:SetAttribute("Lives",current.lives);player:SetAttribute("Spectating",current.lives<=0)
        tell(player,current.lives>0 and "Your wood was lost. You will return to Axeltorv." or "Out of lives. Explore as a ghost until the next round.","warning")
    end)
end
local function addPlayer(player)
    if records[player] then return end
    local stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=player
    local function stat(name) local v=Instance.new("IntValue");v.Name=name;v.Parent=stats;return v end
    records[player]={wood=0,lives=C.LivesPerRound,lastAction=-math.huge,lastHit=-math.huge,protectedUntil=0,
        gathered=stat("Wood gathered"),wins=stat("Wins"),nights=stat("Nights")}
    player.RespawnLocation=spawn;player:SetAttribute("Wood",0);player:SetAttribute("Lives",C.LivesPerRound);player:SetAttribute("Spectating",false)
    player.CharacterAdded:Connect(function(char) character(player,char) end)
    if player.Character then task.spawn(character,player,player.Character) end
end
Players.PlayerAdded:Connect(addPlayer);Players.PlayerRemoving:Connect(function(player) records[player]=nil end)
for _,player in ipairs(Players:GetPlayers()) do addPlayer(player) end
local function startRound()
    round+=1;fuel=C.StartingFuel;cold=0;night=1
    for _,cache in ipairs(caches) do restore(cache) end
    setPhase("Warmup")
    for player,rec in pairs(records) do
        rec.lives=C.LivesPerRound;rec.nights.Value=0;rec.lastAction=-math.huge
        player:SetAttribute("Lives",rec.lives);player:SetAttribute("Spectating",false);wood(player,0)
        if round>1 then
            task.spawn(function()
                if player.Parent==Players then local ok,err=pcall(function() player:LoadCharacterAsync() end);if not ok then warn(err) end end
            end)
        else local root,hum=body(player);if root and hum then root.CFrame=spawn.CFrame+Vector3.new(0,4,0);hum.Health=hum.MaxHealth end end
    end
    all("Welcome to Fredericia. Keep the Axeltorv fire burning for five nights.","day")
end
local function finish(win,reason)
    if not R.active(phase) then return end
    state:SetAttribute("Result",reason)
    if win then for _,rec in pairs(records) do if rec.lives>0 then rec.wins.Value+=1 end end end
    setPhase(win and "Victory" or "Defeat");all(reason,win and "victory" or "warning")
end
local function moveMonsters(dt)
    local now=os.clock()
    for _,enemy in ipairs(enemies) do
        local target,targetRoot,targetHum,nearest=nil,nil,nil,math.huge
        for player,rec in pairs(records) do
            local root,hum=body(player)
            if root and hum and hum.Health>0 and rec.lives>0 and now>=rec.protectedUntil and not inside(root.Position) then
                local d=distance(root.Position,enemy.pos)
                if d<nearest then target,targetRoot,targetHum,nearest=player,root,hum,d end
            end
        end
        local a=now*0.12+enemy.seed*2.399963
        local goal=targetRoot and Vector3.new(targetRoot.Position.X,5,targetRoot.Position.Z) or enemy.anchor+Vector3.new(math.cos(a)*18,0,math.sin(a)*18)
        local offset=goal-enemy.pos
        if offset.Magnitude>0.15 then
            local speed=C.ShadowBaseSpeed+(phase=="Night" and night*C.ShadowExtraSpeedPerNight or 0)
            local nextPos=enemy.pos+offset.Unit*math.min(offset.Magnitude,speed*dt)
            -- Whole-segment validation stops shortcuts through the concave star fort.
            if R.outsideMove(enemy.pos.X,enemy.pos.Z,nextPos.X,nextPos.Z,Map.Protected) then enemy.pos=nextPos end
            local pos=enemy.pos+Vector3.new(0,math.sin(now*3+enemy.seed)*0.4,0)
            enemy.model:PivotTo(CFrame.lookAt(pos,pos+offset.Unit))
        end
        if target and targetRoot and targetHum then
            local rec=records[target]
            if (targetRoot.Position-enemy.pos).Magnitude<7.5 and now-rec.lastHit>=C.ShadowHitCooldown then
                rec.lastHit=now;targetHum:TakeDamage(C.ShadowDamage);tell(target,"A moatwarden hit you! Get back across the moat.","hurt")
            end
        end
    end
end
local accumulated,movement,warned=0,0,false
Run.Heartbeat:Connect(function(dt)
    movement+=dt
    if R.active(phase) and movement>=0.08 then moveMonsters(math.min(movement,0.25));movement=0
    elseif not R.active(phase) then movement=0 end
    accumulated+=dt;if accumulated<0.25 then return end
    local elapsed=accumulated;accumulated=0
    if #Players:GetPlayers()==0 then if phase~="Waiting" then setPhase("Waiting") end;return end
    if phase=="Waiting" then startRound();return end
    if R.active(phase) then
        fuel=R.drain(fuel,phase,night,elapsed,C);cold=fuel<=0 and cold+elapsed or 0
        if cold>=C.ExtinguishedGrace then finish(false,"The Axeltorv fire went cold. Bring more timber next round.");return end
        local alive=0
        for player,rec in pairs(records) do
            if rec.lives>0 then alive+=1 end
            local root,hum=body(player)
            if root and hum and hum.Health>0 and rec.lives>0 then
                if fuel>0 and distance(root.Position,hearth.Position)<=14+13*fuel/C.MaxFuel then hum.Health=math.min(hum.MaxHealth,hum.Health+C.CampHealPerSecond*elapsed) end
                if distance(root.Position,hearth.Position)>390 or root.Position.Y< -24 then root.CFrame=spawn.CFrame+Vector3.new(0,4,0);tell(player,"The trail ends here. You returned to camp.") end
            end
        end
        if alive==0 then finish(false,"The expedition ran out of lives. The town will try again.");return end
        for _,cache in ipairs(caches) do if cache.nextTime>0 and os.clock()>=cache.nextTime then restore(cache) end end
        if phase=="Day" and phaseEnd-workspace:GetServerTimeNow()<=10 and not warned then warned=true;all("Sunset in 10 seconds. Feed the fire at Axeltorv!","warning") end
    end
    if workspace:GetServerTimeNow()>=phaseEnd then
        warned=false
        if phase=="Victory" or phase=="Defeat" then startRound()
        else
            if phase=="Night" then for _,rec in pairs(records) do if rec.lives>0 then rec.nights.Value+=1 end end end
            local nextPhase,nextNight=R.nextPhase(phase,night,C);night=nextNight
            if nextPhase=="Victory" then finish(true,"Five nights survived. Fredericia holds!") else setPhase(nextPhase) end
        end
    end
    fire();publish()
end)
state:SetAttribute("Result","");publish();fire()
