"""Deterministically build an editable Roblox town. Python 3 + shapely 2.1+."""
from pathlib import Path
import json, math, random, xml.etree.ElementTree as ET
from shapely.geometry import Polygon, LineString, Point, box
from shapely.ops import unary_union
from shapely import constrained_delaunay_triangles
ROOT=Path(__file__).resolve().parents[1]
random.seed(1849);serial=0;scene=[]
doc=ET.Element('roblox',version='4')
ET.SubElement(doc,'External').text='null';ET.SubElement(doc,'External').text='nil'
def prop(el,typ,name,value):
    q=ET.SubElement(el.find('Properties'),typ,name=name)
    keys={'Vector3':['X','Y','Z'],'Color3':['R','G','B'],'CoordinateFrame':['X','Y','Z']+[f'R{i}{j}' for i in range(3) for j in range(3)],'UDim2':['XS','XO','YS','YO']}
    if typ in keys:
        for k,v in zip(keys[typ],value):ET.SubElement(q,k).text=str(round(v,6))
    elif typ=='bool':q.text='true' if value else 'false'
    else:q.text=str(value)
    return q
def item(parent,cls,name):
    global serial
    serial+=1;el=ET.SubElement(parent,'Item',{'class':cls,'referent':f'RBX{serial:06d}'})
    ET.SubElement(el,'Properties');prop(el,'string','Name',name);return el
def rot(a=0):
    c,s=math.cos(a),math.sin(a);return [c,0,s,0,1,0,-s,0,c]
MAT={'smooth':272,'neon':288,'wood':512,'slate':800,'concrete':816,'brick':848,'cobble':880,'metal':1088,'grass':1280,'sand':1296,'ground':1360,'asphalt':1376}
def part(parent,name,pos,size,color,mat='smooth',yaw=0,shape='Block',collide=True,alpha=0,matrix=None,cls='Part'):
    p=item(parent,cls,name);matrix=matrix or rot(yaw)
    prop(p,'Vector3','size',size);prop(p,'CoordinateFrame','CFrame',list(pos)+matrix)
    prop(p,'Color3uint8','Color3uint8',0xFF000000|color[0]<<16|color[1]<<8|color[2]);prop(p,'token','Material',MAT[mat])
    for k,v in [('Anchored',True),('CanCollide',collide),('CanTouch',False),('CastShadow',alpha==0)]:prop(p,'bool',k,v)
    prop(p,'float','Transparency',alpha);prop(p,'token','TopSurface',0);prop(p,'token','BottomSurface',0)
    if cls in ['Part','SpawnLocation']:prop(p,'token','shape',{'Ball':0,'Block':1,'Cylinder':2}[shape])
    scene.append(dict(name=name,pos=pos,size=size,color=color,material=mat,matrix=matrix,shape='Wedge' if cls=='WedgePart' else shape,alpha=alpha))
    return p
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def cross(a,b):return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def unit(v):
    n=math.sqrt(dot(v,v));return tuple(x/n for x in v)
def triangle(parent,name,coords,top,depth,color,mat):
    a,b,c=[(x,top-depth/2,z) for x,z in coords]
    ab,ac,bc=sub(b,a),sub(c,a),sub(c,b)
    if dot(ab,ab)>max(dot(ac,ac),dot(bc,bc)):a,c=c,a
    elif dot(ac,ac)>max(dot(ab,ab),dot(bc,bc)):a,b=b,a
    ab,ac,bc=sub(b,a),sub(c,a),sub(c,b)
    normal=cross(ac,ab)
    if dot(normal,normal)<1e-8:return
    right=unit(normal);back=unit(bc);up=unit(cross(bc,right));height=abs(dot(ab,up))
    for edge,end,sign in [(ab,b,1),(ac,c,-1)]:
        length=abs(dot(edge,back))
        if min(length,height)<.01:continue
        r=tuple(v*sign for v in right);z=tuple(v*sign for v in back)
        matrix=[r[0],up[0],z[0],r[1],up[1],z[1],r[2],up[2],z[2]]
        part(parent,name,tuple((x+y)/2 for x,y in zip(a,end)),(depth,height,length),color,mat,matrix=matrix,cls='WedgePart')
def surface(parent,name,geom,top,depth,color,mat='grass'):
    if geom.is_empty:return
    for tri in constrained_delaunay_triangles(geom).geoms:
        triangle(parent,name,list(tri.exterior.coords)[:3],top,depth,color,mat)
def beam(parent,name,a,b,width,height,color,mat='smooth',top=.1):
    dx,dz=b[0]-a[0],b[1]-a[1];length=math.hypot(dx,dz)
    return part(parent,name,((a[0]+b[0])/2,top-height/2,(a[1]+b[1])/2),(width,height,length+.12),color,mat,yaw=math.atan2(dx,dz))
def sign(parent,name,text,pos,width=23,height=5,yaw=0):
    p=part(parent,name,pos,(width,height,.5),(32,52,54),'wood',yaw=yaw,collide=False)
    for face in [2,5]:
        g=item(p,'SurfaceGui','Lettering');prop(g,'token','Face',face);prop(g,'float','PixelsPerStud',28);prop(g,'token','SizingMode',1)
        t=item(g,'TextLabel','Text');prop(t,'UDim2','Size',(1,0,1,0));prop(t,'float','BackgroundTransparency',1)
        prop(t,'string','Text',text);prop(t,'Color3','TextColor3',(0.94,.89,.76));prop(t,'bool','TextScaled',True);prop(t,'token','Font',19)
    return p
def light(parent,color=(1,.76,.44),brightness=1.2,range_=15,name='Lamp'):
    l=item(parent,'PointLight',name);prop(l,'Color3','Color',color);prop(l,'float','Brightness',brightness);prop(l,'float','Range',range_);return l
ws=item(doc,'Workspace','Workspace');prop(ws,'float','Gravity',196.2);prop(ws,'float','FallenPartsDestroyHeight',-60);prop(ws,'bool','StreamingEnabled',False)
terrain=item(ws,'Terrain','Terrain');prop(terrain,'Color3','WaterColor',(.13,.32,.39));prop(terrain,'float','WaterTransparency',.3);prop(terrain,'float','WaterWaveSize',.15);prop(terrain,'float','WaterWaveSpeed',6)
world=item(ws,'Model','LastLightWorld')
landFolder=item(world,'Folder','Land');roads=item(world,'Folder','Streets');houses=item(world,'Folder','Townhouses');ramparts=item(world,'Folder','Ramparts')
decor=item(world,'Folder','Landmarks');trees=item(world,'Folder','TreesAndGardens');water=item(world,'Folder','WaterPreview');supplies=item(world,'Folder','Supplies');camp=item(world,'Model','Camp')
moat_points=[(-190,135),(-170,120),(-158,100),(-173,75),(-180,50),(-148,40),(-138,8),(-142,-20),(-125,-46),(-105,-40),(-95,-65),(-104,-85),(-100,-110),(-75,-114),(-51,-108),(-30,-149),(0,-142),(22,-125),(40,-166),(69,-152),(92,-148),(107,-177),(133,-164),(155,-158)]
moat=LineString(moat_points)
city=Polygon(moat_points+[(182,-158),(182,200),(105,228),(-90,185),(-155,155)])
protected=city.buffer(12,join_style=2).simplify(.7,preserve_topology=True)
land=Polygon([(-350,-290),(190,-290),(190,-120),(180,205),(105,236),(-35,215),(-100,180),(-225,155),(-350,155)])
watercut=moat.buffer(8.5,join_style=2)
surface(landFolder,'OuterGround',land.difference(watercut).difference(city),0,7,(75,98,68))
surface(landFolder,'TownGround',city.difference(watercut),0,7,(107,125,83))
part(water,'Lillebaelt',(0,-2.05,0),(1400,.18,1400),(54,109,128),collide=False,alpha=.12)
part(landFolder,'SeaBed',(0,-17,0),(1000,4,1000),(65,80,74),'ground')
gates=[dict(Name='Sjællandsgade',Inside=[-137,80],Outside=[-212,80],Arch=False),dict(Name='Danmarks Port',Inside=[-100,-17],Outside=[-158,-52],Arch=True),dict(Name='Prinsens Port',Inside=[-78,-84],Outside=[-130,-100],Arch=True),dict(Name='Nørre Port',Inside=[20,-98],Outside=[6,-173],Arch=True),dict(Name='Kongens Port',Inside=[149,-128],Outside=[157,-202],Arch=False)]
cuts=unary_union([LineString([g['Inside'],g['Outside']]).buffer(8.5,cap_style=2) for g in gates])
inner=moat.offset_curve(16,join_style=2)
for width,top,col in [(14,2,(74,101,56)),(10,4.7,(79,115,60)),(5.5,7,(91,132,68))]:
    surface(ramparts,'GrassyBastion',inner.buffer(width,join_style=2).difference(cuts).intersection(city).difference(watercut),top,top+1,col)
core=city.buffer(-19,join_style=2)
xs=[(-134,'Norgesgade'),(-98,'Vendersgade'),(-62,'Gothersgade'),(-26,'Købmagergade'),(20,'Dalegade'),(60,'Bjergegade'),(101,'Dronningensgade'),(142,'Øster Voldgade')]
zs=[(-101,'Prinsensgade'),(-51,'Danmarksgade'),(9,'Jyllandsgade'),(65,'Sjællandsgade'),(112,'Fynsgade'),(159,'Oldenborggade')]
lines=[(name,LineString([(x,-175),(x,190)])) for x,name in xs]+[(name,LineString([(-205,z),(174,z)])) for z,name in zs]
pavements=[];tarmac=[]
for name,line in lines:
    clipped=line.intersection(core)
    if clipped.is_empty:continue
    segments=[clipped] if clipped.geom_type=='LineString' else list(clipped.geoms)
    for seg in segments:
        if seg.geom_type!='LineString':continue
        pavements.append(seg.buffer(6.5,cap_style=2));tarmac.append(seg.buffer(4.25,cap_style=2))
        if seg.length>65:
            p=seg.interpolate(.68,normalized=True);sign(roads,name,name,(p.x+5,4,p.y),18,2.1)
surface(roads,'StreetPavement',unary_union(pavements),.28,.28,(164,163,148),'cobble')
surface(roads,'StreetGrid',unary_union(tarmac),.34,.33,(76,82,82),'asphalt')
plaza=box(-22,-39,16,7);surface(roads,'Axeltorv',plaza,.45,.45,(174,163,140),'cobble')
palette=[(211,185,139),(192,124,91),(182,158,109),(220,211,186),(138,159,153),(166,104,86),(196,192,168)]
def house(x,z,w,d,h,n):
    m=item(houses,'Model',f'Townhouse_{n:03}');col=palette[n%len(palette)]
    part(m,'Facade',(x,h/2+.35,z),(w,h,d),col,'brick' if n%3==0 else 'concrete')
    part(m,'Foundation',(x,.65,z),(w+.5,1.3,d+.5),(113,113,103),'slate')
    roof=(155+n%4*10,74+n%3*8,49+n%2*9)
    for side in (-1,1):part(m,'TiledGable',(x,h+2.5,z+side*d/4),(w+1.4,4.5,d/2+.7),roof,'brick',yaw=0 if side==-1 else math.pi,cls='WedgePart')
    part(m,'Chimney',(x+w*.25,h+6.2,z+2),(2.2,5,2.2),(113,74,63),'brick')
    for side in (-1,1):
        for level in range(1,1+max(1,int(h/7))):
            for dx in (-w*.26,w*.26):
                part(m,'WindowFrame',(x+dx,level*6-1,z+side*(d/2+.12)),(3.1,3.8,.3),(230,223,202),'wood',collide=False)
                part(m,'Window',(x+dx,level*6-1,z+side*(d/2+.31)),(2.5,3.2,.12),(241,196,117) if n%5==0 else (60,88,96),'neon' if n%5==0 else 'smooth',collide=False)
    part(m,'Door',(x,2.8,z-d/2-.18),(3.8,5.1,.3),(43,66,63),'wood',collide=False)
reserved=unary_union([Point(112,-23).buffer(15),Point(-93,34).buffer(14),Point(-82,-87).buffer(12),Point(-66,-103).buffer(13)])
count=0
for i in range(len(xs)-1):
    x1,x2=xs[i][0]+8,xs[i+1][0]-8
    for j in range(len(zs)-1):
        z1,z2=zs[j][0]+9,zs[j+1][0]-9;depth=(z2-z1-3)/2
        for k in (0,1):
            foot=box(x1,z1+k*(depth+3),x2,z1+k*(depth+3)+depth)
            if core.contains(foot) and not foot.intersects(plaza.buffer(1)) and not foot.intersects(reserved):
                count+=1;house((x1+x2)/2,foot.centroid.y,x2-x1,depth,random.choice([12,15,18,19]),count)
def church(name,x,z,white):
    m=item(decor,'Model',name);col=(215,209,187) if white else (159,92,69)
    part(m,'Nave',(x,9,z),(18,18,29),col,'brick')
    for side in (-1,1):part(m,'Roof',(x,21,z+side*7.25),(19.5,6,15),(95,99,94),'slate',yaw=0 if side==-1 else math.pi,cls='WedgePart')
    part(m,'Tower',(x,18,z-18),(11,36,11),col,'brick');part(m,'Belfry',(x,34,z-18),(12,4,12),(222,212,176),'concrete')
    for side in (-1,1):part(m,'Spire',(x,41,z-18+side*2.9),(12.5,11,6.1),(68,100,91),'metal',yaw=0 if side==-1 else math.pi,cls='WedgePart')
    sign(m,name,name,(x,3,z-24),22,3)
church('Trinitatis Kirke',112,-23,False);church('Sct. Michaelis Kirke',-93,34,True)
tower=item(decor,'Model','Det Hvide Vandtårn');vertical=[0,1,0,1,0,0,0,0,-1]
part(tower,'TowerBase',(-66,11,-103),(15,12,15),(196,193,166),'concrete')
part(tower,'WhiteTower',(-66,22,-103),(20,13,13),(230,224,202),'concrete',shape='Cylinder',matrix=vertical)
part(tower,'TowerCrown',(-66,32.8,-103),(3,16,16),(222,217,199),'concrete',shape='Cylinder',matrix=vertical)
for n in range(8):
    a=n*math.pi/4;part(tower,'ObservationWindow',(-66+6.55*math.sin(a),29,-103+6.55*math.cos(a)),(2.6,3,.35),(60,81,91),yaw=a)
sign(tower,'TowerSign','DET HVIDE VANDTÅRN',(-66,8,-112),25,3)
statue=item(decor,'Model','Landsoldaten');bronze=(70,96,79)
part(statue,'Pedestal',(-83,3.5,-81),(7,7,7),(176,171,153),'concrete');part(statue,'Coat',(-83,11,-81),(3.8,5.6,2.3),bronze,'metal')
part(statue,'Head',(-83,15,-81),(2.2,2.2,2.2),bronze,'metal',shape='Ball');part(statue,'Cap',(-83,16,-81),(2.6,.8,2.6),bronze,'metal')
for side in (-1,1):part(statue,'Leg',(-83+side*.9,7.8,-81),(1.2,2.7,1.4),bronze,'metal')
part(statue,'Rifle',(-80.4,12,-81),(.5,8,.5),bronze,'metal');part(statue,'RaisedArm',(-85.3,13.8,-81),(1,4.4,1),bronze,'metal');sign(statue,'Sign','LANDSOLDATEN',(-83,3,-85),13,2)
patrols=[]
for g in gates:
    a,b=g['Inside'],g['Outside'];dx,dz=b[0]-a[0],b[1]-a[1];n=math.hypot(dx,dz);dx/=n;dz/=n;angle=math.atan2(dx,dz)
    beam(ramparts,g['Name']+'_Bridge',a,b,13,1,(148,135,107),'wood',1.8)
    for side in (-1,1):
        ox,oz=dz*side*6.4,-dx*side*6.4;beam(ramparts,'BridgeRail',(a[0]+ox,a[1]+oz),(b[0]+ox,b[1]+oz),.5,.7,(70,81,74),'metal',4.1)
    gx,gz=a[0]+dx*10,a[1]+dz*10
    if g['Arch']:
        for side in (-1,1):part(ramparts,'GatePier',(gx+dz*side*8.5,7,gz-dx*side*8.5),(4,14,7),(174,158,129),'brick',yaw=angle)
        part(ramparts,'GateLintel',(gx,15,gz),(21,4,7),(194,181,151),'concrete',yaw=angle)
    sign(ramparts,g['Name'],g['Name'].upper(),(gx,19 if g['Arch'] else 8,gz),26,3.5,angle)
    patrols.append([round(b[0]+dx*24,3),round(b[1]+dz*24,3)])
    sign(ramparts,'DangerSign','FARE / DANGER\nMONSTERS BEYOND THE MOAT',(b[0]+dz*10,6,b[1]-dx*10),19,6,angle)
def tree(x,z,s=1):
    m=item(trees,'Model','LindenTree');part(m,'Trunk',(x,4*s,z),(1.8*s,8*s,1.8*s),(100,81,60),'wood')
    part(m,'Crown',(x,10*s,z),(10*s,10*s,9*s),random.choice([(73,109,65),(93,126,69),(62,100,67)]),'grass',shape='Ball',collide=False)
for _ in range(105):
    x,z=random.uniform(-285,165),random.uniform(-253,150);p=Point(x,z)
    if land.contains(p) and not city.contains(p) and moat.distance(p)>16 and all(LineString([g['Inside'],g['Outside']]).distance(p)>17 for g in gates):tree(x,z,random.uniform(.8,1.25))
for x,z in [(160,-90),(160,-40),(160,20),(158,80),(157,137),(-120,134),(45,133),(77,83),(-16,180),(26,180)]:tree(x,z,.75)
cache_locations=[]
def cache(x,z,yield_,regrow):
    m=item(supplies,'Model',f'TimberCache_{len(cache_locations)+1:02}')
    log=part(m,'GatherLog',(x,1.5,z),(7,2.4,3.6),(125,88,52),'wood',yaw=.25)
    for dx in (-2.4,0,2.4):part(m,'LogEnd',(x+dx,2.1,z-1.6),(1.8,1.8,.25),(187,143,84),'wood',shape='Ball',collide=False)
    marker=part(m,'CacheMarker',(x,5,z),(1,1,1),(230,186,82),'neon',shape='Ball',collide=False);light(marker,brightness=.7,range_=8)
    pr=item(log,'ProximityPrompt','GatherPrompt');prop(pr,'string','ActionText','Collect timber');prop(pr,'string','ObjectText',f'Timber cache | +{yield_} wood')
    prop(pr,'float','HoldDuration',.85);prop(pr,'float','MaxActivationDistance',10);prop(pr,'bool','RequiresLineOfSight',False);prop(pr,'bool','ClickablePrompt',True)
    v=item(log,'IntValue','Yield');prop(v,'int','Value',yield_);v=item(log,'NumberValue','Regrow');prop(v,'double','Value',regrow)
    cache_locations.append([x,z,yield_])
for x,z in [(7,-29),(-53,-42),(30,17),(68,104),(-123,153),(151,157)]:cache(x,z,2,900)
for x,z in patrols:cache(x+8,z+13,6,48);part(decor,'SupplyCrate',(x+12,2,z+16),(4,4,4),(118,92,62),'wood')
part(camp,'FireBed',(0,.9,0),(6,1.2,6),(72,67,61),'slate')
for n in range(12):
    a=n*math.pi/6;part(camp,'FireStone',(math.cos(a)*4,.9,math.sin(a)*4),(1.7,1.6,1.7),(124,122,107),'slate',shape='Ball')
for a in [.65,-.65]:part(camp,'FireLog',(0,1.25,0),(1.2,1.2,6.6),(93,61,40),'wood',yaw=a)
hearth=part(camp,'Hearth',(0,1.9,0),(2.5,.65,2.5),(255,125,45),'neon',collide=False)
flame=item(hearth,'Fire','Flame');prop(flame,'float','Size',6);prop(flame,'float','Heat',8);prop(flame,'Color3','Color',(1,.58,.16));prop(flame,'Color3','SecondaryColor',(1,.15,.025));light(hearth,(1,.66,.33),3.3,52,'FireLight')
pr=item(hearth,'ProximityPrompt','FeedPrompt');prop(pr,'string','ActionText','Add wood (+12 fuel)');prop(pr,'string','ObjectText','Axeltorv campfire');prop(pr,'float','HoldDuration',.45);prop(pr,'float','MaxActivationDistance',10);prop(pr,'bool','RequiresLineOfSight',False);prop(pr,'bool','ClickablePrompt',True)
for x,z in [(-12,-10),(10,-10)]:
    part(camp,'Bench',(x,1.8,z),(7,1,2.8),(114,80,50),'wood')
    for dx in [-2.4,2.4]:part(camp,'BenchLeg',(x+dx,.7,z),(.8,1.5,2),(54,65,61),'metal')
sign(camp,'AxeltorvSign','AXELTORV\nFIVE NIGHTS. ONE FIRE.',(-2,7,-21),27,7)
sign(camp,'SupplyDirections','CITY CACHES: +2\nBEYOND THE MOAT: +6\nMONSTERS CANNOT CROSS.',(12,5,1),16,6,-math.pi/2)
part(camp,'Flagpole',(-17,13,-21),(.35,26,.35),(185,185,177),'metal')
part(camp,'Dannebrog',(-12.4,24,-21),(8.5,5.4,.12),(183,32,46),collide=False)
part(camp,'FlagCrossHorizontal',(-12.4,24,-21),(8.5,.75,.2),(245,242,230),collide=False);part(camp,'FlagCrossVertical',(-14.1,24,-21),(.75,5.4,.23),(245,242,230),collide=False)
for x,z in [(-19,5),(15,-34),(-57,15),(26,-46),(110,65),(-96,-43),(24,112),(147,115)]:
    part(decor,'StreetlampPole',(x,6,z),(.55,12,.55),(41,54,54),'metal');lamp=part(decor,'Streetlamp',(x,12,z),(2,2.4,2),(245,204,137),'neon',collide=False);light(lamp)
beam(decor,'Østerstrand',(184,-110),(184,170),7,1.2,(196,187,144),'sand',-.3)
beam(decor,'CoastalPromenade',(172,-136),(172,175),5,.3,(175,167,143),'cobble',.3);sign(decor,'BeachSign','ØSTERSTRAND / LILLEBÆLT',(169,4,50),25,3,-math.pi/2)
for x,z in [(-110,-58),(-50,-123),(50,-137),(124,-143)]:
    part(decor,'CannonCarriage',(x,7.5,z),(4,2,4),(96,78,50),'wood');part(decor,'CannonBarrel',(x,9,z-2),(1.8,1.8,7),(48,65,57),'metal')
    for side in (-1,1):part(decor,'CannonWheel',(x+side*2.3,7.8,z),(.5,2.5,2.5),(64,56,43),'wood',shape='Cylinder')
spawn=part(world,'CampSpawn',(0,.65,12),(7,.6,7),(175,161,128),'cobble',alpha=1,cls='SpawnLocation');prop(spawn,'bool','Neutral',True);prop(spawn,'int','Duration',5);prop(spawn,'bool','Enabled',True)
camera=item(ws,'Camera','Camera');pos=(300,310,380);target=(-15,0,-15);back=unit(sub(pos,target));right=unit(cross((0,1,0),back));up=cross(back,right)
matrix=[right[0],up[0],back[0],right[1],up[1],back[1],right[2],up[2],back[2]]
prop(camera,'CoordinateFrame','CFrame',list(pos)+matrix);prop(camera,'float','FieldOfView',65);prop(camera,'token','CameraType',5);prop(ws,'Ref','CurrentCamera',camera.get('referent'))
lighting=item(doc,'Lighting','Lighting');item(lighting,'Sky','Sky');prop(lighting,'float','ClockTime',15);prop(lighting,'float','Brightness',2.5);prop(lighting,'bool','GlobalShadows',True);prop(lighting,'float','FogStart',100);prop(lighting,'float','FogEnd',900)
prop(lighting,'Color3','Ambient',(.46,.5,.47));prop(lighting,'Color3','OutdoorAmbient',(.52,.56,.53));prop(lighting,'Color3','FogColor',(.64,.75,.71))
bloom=item(lighting,'BloomEffect','WarmGlow');prop(bloom,'float','Intensity',.25);prop(bloom,'float','Size',18);prop(bloom,'float','Threshold',1.6)
data=dict(Protected=[[round(x,3),round(z,3)] for x,z in list(protected.exterior.coords)[:-1]],Moat=moat_points,Patrols=patrols,Caches=cache_locations,Gates=[{k:g[k] for k in ['Name','Inside','Outside']} for g in gates])
def lua(v):
    if isinstance(v,str):return json.dumps(v,ensure_ascii=False)
    if isinstance(v,dict):return '{'+','.join(k+'='+lua(x) for k,x in v.items())+'}'
    if isinstance(v,(list,tuple)):return '{'+','.join(lua(x) for x in v)+'}'
    return str(v)
(ROOT/'src/MapData.luau').write_text('-- Generated, compressed interpretation of Fredericia.\nreturn '+lua(data)+'\n')
rs=item(doc,'ReplicatedStorage','ReplicatedStorage');shared=item(rs,'Folder','LastLight')
for name in ['Config','Rules','MapData']:
    m=item(shared,'ModuleScript',name);prop(m,'ProtectedString','Source',(ROOT/f'src/{name}.luau').read_text())
item(shared,'Folder','State');item(shared,'RemoteEvent','Feedback')
sss=item(doc,'ServerScriptService','ServerScriptService');s=item(sss,'Script','SurvivalServer');prop(s,'ProtectedString','Source',(ROOT/'src/Server.server.luau').read_text());prop(s,'bool','Disabled',False)
starter=item(doc,'StarterPlayer','StarterPlayer');prop(starter,'float','CameraMaxZoomDistance',110);prop(starter,'float','CameraMinZoomDistance',6);prop(starter,'float','CharacterWalkSpeed',22)
scripts=item(starter,'StarterPlayerScripts','StarterPlayerScripts');s=item(scripts,'LocalScript','SurvivalHUD');prop(s,'ProtectedString','Source',(ROOT/'src/Client.client.luau').read_text());prop(s,'bool','Disabled',False)
characters=item(starter,'StarterCharacterScripts','StarterCharacterScripts');s=item(characters,'Script','Health');prop(s,'ProtectedString','Source','-- The server campfire provides healing.\n')
for cls in ['StarterGui','Players','SoundService']:item(doc,cls,cls)
ET.indent(doc,space='  ');ET.ElementTree(doc).write(ROOT/'Fredericia_Last_Light.rbxlx',encoding='utf-8',xml_declaration=False)
(ROOT/'scene.json').write_text(json.dumps(dict(parts=scene,map=data),separators=(',',':')))
print(f'Built {serial} instances, {len(scene)} parts, {count} townhouses, '+str(sum(p['name']=='GrassyBastion' for p in scene))+' bastion wedges')
