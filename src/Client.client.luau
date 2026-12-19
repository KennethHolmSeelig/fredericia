local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local player=Players.LocalPlayer
local shared=RS:WaitForChild("LastLight")
local C=require(shared.Config);local R=require(shared.Rules);local Map=require(shared.MapData)
local state=shared:WaitForChild("State");local feedback=shared:WaitForChild("Feedback")
local colors={panel=Color3.fromRGB(20,34,39),paper=Color3.fromRGB(244,233,207),muted=Color3.fromRGB(160,181,176),gold=Color3.fromRGB(242,188,94),green=Color3.fromRGB(139,199,151),red=Color3.fromRGB(245,112,90),blue=Color3.fromRGB(114,174,193),dark=Color3.fromRGB(10,21,28)}
local function make(class,props,parent)
    local o=Instance.new(class);for k,v in pairs(props) do o[k]=v end;o.Parent=parent;return o
end
local gui=make("ScreenGui",{Name="FredericiaHUD",ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},player:WaitForChild("PlayerGui"))
local function round(o,r) make("UICorner",{CornerRadius=UDim.new(0,r or 12)},o) end
local function panel(size,pos,anchor)
    local p=make("Frame",{Size=size,Position=pos,AnchorPoint=anchor or Vector2.zero,BackgroundColor3=colors.panel,BackgroundTransparency=0.08,BorderSizePixel=0},gui)
    round(p);make("UIStroke",{Color=Color3.fromRGB(78,99,95),Transparency=0.55},p);return p
end
local function label(p,t,size,pos,dim,color,bold)
    return make("TextLabel",{Text=t,TextSize=size,Position=pos,Size=dim,BackgroundTransparency=1,TextColor3=color or colors.paper,Font=bold and Enum.Font.BuilderSansBold or Enum.Font.BuilderSans,TextXAlignment=Enum.TextXAlignment.Left},p)
end
local function fit(o,min,max) o.TextScaled=true;make("UITextSizeConstraint",{MinTextSize=min,MaxTextSize=max},o) end
local function button(p,t,pos,dim)
    local b=make("TextButton",{Text=t,Position=pos,Size=dim,BackgroundColor3=colors.gold,TextColor3=colors.dark,Font=Enum.Font.BuilderSansBold,TextSize=14,BorderSizePixel=0},p);round(b,8);return b
end
local head=panel(UDim2.new(.94,0,0,145),UDim2.new(.5,0,0,12),Vector2.new(.5,0))
make("UISizeConstraint",{MaxSize=Vector2.new(640,145)},head)
label(head,"FREDERICIA",21,UDim2.fromOffset(16,8),UDim2.new(.7,0,0,25),colors.paper,true)
label(head,"LAST LIGHT / SURVIVE FIVE NIGHTS",10,UDim2.fromOffset(17,33),UDim2.new(.85,0,0,16),colors.muted)
local helpButton=button(head,"?",UDim2.new(1,-48,0,10),UDim2.fromOffset(32,30))
local phaseLabel=label(head,"GETTING READY",15,UDim2.fromOffset(16,56),UDim2.new(1,-112,0,25),colors.gold,true);fit(phaseLabel,10,15)
local timer=label(head,"--:--",20,UDim2.new(1,-90,0,56),UDim2.fromOffset(74,25),colors.paper,true);timer.TextXAlignment=Enum.TextXAlignment.Right
local bar=make("Frame",{Position=UDim2.fromOffset(16,91),Size=UDim2.new(1,-32,0,8),BackgroundColor3=colors.dark,BorderSizePixel=0},head);round(bar,5)
local fill=make("Frame",{Size=UDim2.fromScale(.7,1),BackgroundColor3=colors.gold,BorderSizePixel=0},bar);round(fill,5)
local fuelLabel=label(head,"FIRE 70%",13,UDim2.fromOffset(16,107),UDim2.new(.35,0,0,24),colors.gold,true)
local woodLabel=label(head,"WOOD 0 / 18",13,UDim2.new(.35,0,0,107),UDim2.new(.37,0,0,24),colors.paper,true)
local livesLabel=label(head,"3 LIVES",13,UDim2.new(.73,0,0,107),UDim2.new(.27,-16,0,24),colors.paper,true);livesLabel.TextXAlignment=Enum.TextXAlignment.Right
local status=panel(UDim2.new(.9,0,0,64),UDim2.new(.5,0,1,-24),Vector2.new(.5,1));make("UISizeConstraint",{MaxSize=Vector2.new(540,64)},status)
local zone=label(status,"AXELTORV / SAFE INSIDE THE MOAT",13,UDim2.fromOffset(14,7),UDim2.new(1,-28,0,24),colors.green,true);fit(zone,10,13)
local objective=label(status,"Find timber and feed the fire.",12,UDim2.fromOffset(14,31),UDim2.new(1,-28,0,22),colors.muted);fit(objective,10,12)
local toast=panel(UDim2.new(.88,0,0,52),UDim2.new(.5,0,0,171),Vector2.new(.5,0));make("UISizeConstraint",{MaxSize=Vector2.new(620,52)},toast)
local toastLabel=label(toast,"",15,UDim2.fromOffset(14,5),UDim2.new(1,-28,1,-10),colors.paper,true);toastLabel.TextWrapped=true;toast.Visible=false
local toastUntil=0
local flash=make("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=colors.red,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=30,Active=false},gui)
feedback.OnClientEvent:Connect(function(message,kind)
    toastLabel.Text=message;toastLabel.TextColor3=(kind=="warning" or kind=="hurt") and colors.red or colors.paper
    toast.Visible=true;toastUntil=os.clock()+((kind=="gather" or kind=="fire") and 2.2 or 4.5)
    if kind=="hurt" then flash.BackgroundTransparency=.82;Tween:Create(flash,TweenInfo.new(.5),{BackgroundTransparency=1}):Play() end
end)
local mini=panel(UDim2.fromOffset(190,218),UDim2.new(1,-16,1,-16),Vector2.new(1,1))
label(mini,"N ↑  FÆSTNINGEN",11,UDim2.fromOffset(10,5),UDim2.fromOffset(170,23),colors.muted,true)
local map=make("Frame",{Position=UDim2.fromOffset(10,31),Size=UDim2.fromOffset(170,170),BackgroundColor3=Color3.fromRGB(55,78,65),BorderSizePixel=0,ClipsDescendants=true},mini);round(map,8)
local function mapPoint(x,z) return Vector2.new((x+300)/500*170,(z+250)/490*170) end
local function line(a,b,color,width)
    local d=b-a;make("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2),Size=UDim2.fromOffset(d.Magnitude,width),Rotation=math.deg(math.atan2(d.Y,d.X)),BackgroundColor3=color,BorderSizePixel=0},map)
end
for i=1,#Map.Moat-1 do local a,b=Map.Moat[i],Map.Moat[i+1];line(mapPoint(a[1],a[2]),mapPoint(b[1],b[2]),colors.blue,4) end
for _,g in ipairs(Map.Gates) do line(mapPoint(g.Inside[1],g.Inside[2]),mapPoint(g.Outside[1],g.Outside[2]),colors.paper,2) end
local function dot(x,z,size,color)
    local p=mapPoint(x,z);local o=make("Frame",{Size=UDim2.fromOffset(size,size),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(p.X,p.Y),BackgroundColor3=color,BorderSizePixel=0},map);round(o,size);return o
end
dot(0,0,8,colors.gold);for _,c in ipairs(Map.Caches) do dot(c[1],c[2],3,colors.gold) end
local playerDot=dot(0,0,7,Color3.new(1,1,1));playerDot.ZIndex=3
local help=panel(UDim2.new(.88,0,0,322),UDim2.fromScale(.5,.52),Vector2.new(.5,.5));make("UISizeConstraint",{MaxSize=Vector2.new(510,322)},help);help.ZIndex=10
local title=label(help,"HOLD FREDERICIA",24,UDim2.fromOffset(22,16),UDim2.new(1,-44,0,34),colors.gold,true);title.ZIndex=11
local instructions=label(help,"1   Keep the Axeltorv fire burning for 5 nights.\n\n2   Hold E, gamepad X, or the on-screen prompt to collect and add wood.\n\n3   Town caches: +2 wood. Outer caches: +6 and replenish.\n\n4   Moatwardens stay outside. Retreat over a bridge. You have 3 lives.",14,UDim2.fromOffset(22,62),UDim2.new(1,-44,0,190),colors.paper)
instructions.TextWrapped=true;instructions.TextYAlignment=Enum.TextYAlignment.Top;instructions.ZIndex=11;fit(instructions,12,14)
local close=button(help,"READY — EXPLORE THE TOWN",UDim2.new(0,22,1,-52),UDim2.new(1,-44,0,34));close.ZIndex=11
close.Activated:Connect(function() help.Visible=false end);helpButton.Activated:Connect(function() help.Visible=not help.Visible end)
local result=panel(UDim2.new(.9,0,0,174),UDim2.fromScale(.5,.5),Vector2.new(.5,.5));make("UISizeConstraint",{MaxSize=Vector2.new(570,174)},result);result.Visible=false
local resultTitle=label(result,"FREDERICIA HOLDS",26,UDim2.fromOffset(20,18),UDim2.new(1,-40,0,42),colors.gold,true);fit(resultTitle,18,26)
local reason=label(result,"",16,UDim2.fromOffset(20,66),UDim2.new(1,-40,0,52));reason.TextWrapped=true
local restart=label(result,"",13,UDim2.fromOffset(20,130),UDim2.new(1,-40,0,24),colors.muted)
local lastPhase=""
local function refresh()
    local phase=state:GetAttribute("Phase") or "Waiting";local night=state:GetAttribute("Night") or 1
    local fuel=state:GetAttribute("Fuel") or C.StartingFuel;local sec=state:GetAttribute("TimeLeft") or 0
    local lives=player:GetAttribute("Lives") or C.LivesPerRound
    fuelLabel.Text="FIRE "..math.ceil(fuel).."%";woodLabel.Text="WOOD "..(player:GetAttribute("Wood") or 0).." / "..C.BackpackCapacity;livesLabel.Text=lives..(lives==1 and " LIFE" or " LIVES")
    fill.Size=UDim2.fromScale(math.clamp(fuel/C.MaxFuel,0,1),1);fill.BackgroundColor3=fuel<25 and colors.red or colors.gold;fuelLabel.TextColor3=fill.BackgroundColor3
    timer.Text=string.format("%02d:%02d",math.floor(sec/60),sec%60)
    if phase=="Day" or phase=="Night" then phaseLabel.Text=string.upper(phase).." "..night.." / 5 · "..(phase=="Day" and "GATHER TIMBER" or "KEEP THE FIRE LIT")
    elseif phase=="Warmup" then phaseLabel.Text="PREPARE YOUR EXPEDITION"
    elseif phase=="Victory" then phaseLabel.Text="FREDERICIA HOLDS"
    elseif phase=="Defeat" then phaseLabel.Text="THE EXPEDITION ENDS" else phaseLabel.Text="WAITING FOR EXPLORERS" end
    result.Visible=phase=="Victory" or phase=="Defeat"
    if result.Visible then
        help.Visible=false;resultTitle.Text=phase=="Victory" and "FREDERICIA HOLDS" or "THE LAST LIGHT FADES"
        resultTitle.TextColor3=phase=="Victory" and colors.gold or colors.red;reason.Text=state:GetAttribute("Result") or "";restart.Text="Next expedition in "..sec.." seconds"
    end
    if phase=="Day" and lastPhase=="Warmup" then help.Visible=false end
    lastPhase=phase
end
state.AttributeChanged:Connect(refresh);player:GetAttributeChangedSignal("Wood"):Connect(refresh);player:GetAttributeChangedSignal("Lives"):Connect(refresh);refresh()
local accumulated=0
Run.RenderStepped:Connect(function(dt)
    accumulated+=dt;if accumulated<.1 then return end;accumulated=0
    if os.clock()>toastUntil then toast.Visible=false end
    local cam=workspace.CurrentCamera;mini.Visible=cam and cam.ViewportSize.X>=850 or false
    status.Position=UDim2.new(.5,0,1,Input.TouchEnabled and -104 or -24)
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid");if not root then return end
    local p=root.Position;local pt=mapPoint(p.X,p.Z);playerDot.Position=UDim2.fromOffset(math.clamp(pt.X,3,167),math.clamp(pt.Y,3,167))
    if player:GetAttribute("Spectating") then zone.Text="GHOST EXPLORER / NEXT ROUND SOON";zone.TextColor3=colors.blue
    elseif R.inside(p.X,p.Z,Map.Protected) then zone.Text=Vector3.new(p.X,0,p.Z).Magnitude<28 and "AXELTORV / CAMPFIRE" or "INSIDE THE MOAT / SAFE FROM MONSTERS";zone.TextColor3=colors.green
    else zone.Text="BEYOND THE MOAT / EXTREME DANGER";zone.TextColor3=colors.red end
    local fuel=state:GetAttribute("Fuel") or 0
    if fuel<=0 and R.active(state:GetAttribute("Phase")) then objective.Text="FIRE OUT — add wood within "..(state:GetAttribute("ColdSeconds") or 0).."s!";objective.TextColor3=colors.red
    elseif hum and hum.Health<50 then objective.Text="Health "..math.ceil(hum.Health).."% — recover beside the campfire.";objective.TextColor3=colors.red
    else objective.Text=(player:GetAttribute("Wood") or 0)>0 and "Bring timber to Axeltorv. Each log restores 12 fuel." or "Look for golden cache markers. Outer caches give more wood.";objective.TextColor3=colors.muted end
end)
