-- Pure resource rules and geometry, also exercised outside Roblox in tests.
local R={}
function R.active(phase) return phase=="Day" or phase=="Night" end
function R.duration(phase,c)
    if phase=="Warmup" then return c.WarmupSeconds end
    if phase=="Day" then return c.DaySeconds end
    if phase=="Night" then return c.NightSeconds end
    return c.IntermissionSeconds
end
function R.feed(fuel,wood,c)
    if wood<1 or fuel>=c.MaxFuel then return fuel,wood,false end
    return math.min(c.MaxFuel,fuel+c.FuelPerWood),wood-1,true
end
function R.harvest(wood,remaining,c)
    local amount=math.max(0,math.min(c.BackpackCapacity-wood,remaining))
    return wood+amount,remaining-amount,amount
end
function R.drain(fuel,phase,night,dt,c)
    if not R.active(phase) then return fuel end
    local rate=phase=="Night" and c.NightDrain+math.max(0,night-1)*c.ExtraDrainPerNight or c.DayDrain
    return math.max(0,fuel-rate*math.max(0,dt))
end
function R.nextPhase(phase,night,c)
    if phase=="Warmup" then return "Day",1 end
    if phase=="Day" then return "Night",night end
    if night>=c.NightsToWin then return "Victory",night end
    return "Day",night+1
end
function R.canInteract(phase,lives,health,distance,enabled,now,last,c)
    return R.active(phase) and lives>0 and health>0 and distance<=c.InteractionDistance
        and enabled and now-last>=c.ActionCooldown
end
local function cross(a,b,c) return (b[1]-a[1])*(c[2]-a[2])-(b[2]-a[2])*(c[1]-a[1]) end
local function on(a,b,p)
    return math.abs(cross(a,b,p))<0.00001 and p[1]>=math.min(a[1],b[1])-0.00001
        and p[1]<=math.max(a[1],b[1])+0.00001 and p[2]>=math.min(a[2],b[2])-0.00001 and p[2]<=math.max(a[2],b[2])+0.00001
end
function R.inside(x,z,poly)
    local result=false;local j=#poly
    for i=1,#poly do
        local a,b=poly[i],poly[j]
        if on(a,b,{x,z}) then return true end
        if (a[2]>z)~=(b[2]>z) and x<(b[1]-a[1])*(z-a[2])/(b[2]-a[2])+a[1] then result=not result end
        j=i
    end
    return result
end
function R.intersects(a,b,c,d)
    return (cross(a,b,c)*cross(a,b,d)<0 and cross(c,d,a)*cross(c,d,b)<0)
        or on(a,b,c) or on(a,b,d) or on(c,d,a) or on(c,d,b)
end
function R.outsideMove(ax,az,bx,bz,poly)
    if R.inside(bx,bz,poly) then return false end
    for i=1,#poly do
        if R.intersects({ax,az},{bx,bz},poly[i],poly[i%#poly+1]) then return false end
    end
    return true
end
return table.freeze(R)
