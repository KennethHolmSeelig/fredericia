local C=require("../src/Config")
local R=require("../src/Rules")
local M=require("../src/MapData")
local checks=0
local function check(ok,label) assert(ok,label);checks+=1 end
local f,w,ok=R.feed(98,3,C);check(f==100 and w==2 and ok,"Fuel cap")
f,w,ok=R.feed(100,3,C);check(w==3 and not ok,"Full fire preserves wood")
f,w,ok=R.feed(0,0,C);check(f==0 and not ok,"Empty pack cannot relight fire")
f,w,ok=R.feed(0,1,C);check(f==12 and w==0 and ok,"Relight fire")
local bag,left,gain=R.harvest(17,6,C);check(bag==18 and left==5 and gain==1,"Partial harvest preserves remaining cache")
bag,left,gain=R.harvest(18,6,C);check(gain==0 and left==6,"Full pack preserves cache")
check(R.drain(1,"Night",5,100,C)==0,"Fuel cannot become negative")
check(R.drain(55,"Warmup",1,100,C)==55,"Warmup pauses fuel")
check(R.drain(55,"Victory",5,100,C)==55,"Victory pauses fuel")
check(R.drain(100,"Night",5,1,C)<R.drain(100,"Night",1,1,C),"Later nights harder")
local phase,night="Warmup",1
for i=1,10 do phase,night=R.nextPhase(phase,night,C);check(phase~="Victory","No early victory "..i) end
phase,night=R.nextPhase(phase,night,C);check(phase=="Victory" and night==5,"Victory after fifth night")
check(R.canInteract("Day",3,100,8,true,2,0,C),"Valid interaction")
for _,a in ipairs({{"Warmup",3,100,8,true,2,0},{"Day",0,100,8,true,2,0},{"Day",3,0,8,true,2,0},{"Day",3,100,99,true,2,0},{"Day",3,100,8,false,2,0},{"Day",3,100,8,true,.2,0}}) do
    check(not R.canInteract(a[1],a[2],a[3],a[4],a[5],a[6],a[7],C),"Reject invalid interaction")
end
check(R.inside(0,0,M.Protected),"Camp safe")
for _,g in ipairs(M.Gates) do
    check(R.inside(g.Inside[1],g.Inside[2],M.Protected),g.Name.." enters town")
    check(not R.inside(g.Outside[1],g.Outside[2],M.Protected),g.Name.." reaches outside")
end
for _,p in ipairs(M.Caches) do check(R.inside(p[1],p[2],M.Protected)==(p[3]==2),"Cache risk matches reward") end
local sq={{-2,-2},{2,-2},{2,2},{-2,2}}
check(R.inside(2,0,sq),"Boundary protected")
check(not R.outsideMove(-5,0,5,0,sq),"No outside-to-outside shortcut through town")
check(not R.outsideMove(-5,2,5,2,sq),"No boundary grazing")
check(R.outsideMove(-5,5,5,5,sq),"Outside movement allowed")
math.randomseed(1849)
for _,anchor in ipairs(M.Patrols) do
    local x,z=anchor[1],anchor[2];check(not R.inside(x,z,M.Protected),"Patrol starts outside")
    for _=1,3000 do
        local bx,bz=x+(math.random()-.5)*8,z+(math.random()-.5)*8
        if R.outsideMove(x,z,bx,bz,M.Protected) then x,z=bx,bz end
        assert(not R.inside(x,z,M.Protected),"Monster crossed moat")
    end
end
local total=0
for n=1,5 do total+=C.DaySeconds*C.DayDrain+C.NightSeconds*(C.NightDrain+(n-1)*C.ExtraDrainPerNight) end
check(total>C.StartingFuel+12*C.FuelPerWood,"City supplies alone insufficient")
check(C.StartingFuel+36*C.FuelPerWood>total,"Manageable solo haul can sustain whole round")
print("PASS: "..checks.." checks and 15,000 random monster movement steps")
