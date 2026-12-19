"""A geometry preview, not a screenshot from Roblox. Requires Blender 4.x."""
import bpy,json,math
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
data=json.loads((ROOT/'scene.json').read_text())
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def cube(wedge=False):
    if wedge:return [(-.5,-.5,-.5),(.5,-.5,-.5),(-.5,-.5,.5),(.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)],[(0,2,3,1),(2,4,5,3),(0,1,5,4),(0,4,2),(1,3,5)]
    return [(x,y,z) for x in (-.5,.5) for y in (-.5,.5) for z in (-.5,.5)],[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
def sphere():
    v=[];f=[];n=10;rings=7
    for r in range(rings+1):
        t=math.pi*r/rings
        for s in range(n):
            a=2*math.pi*s/n;v.append((.5*math.sin(t)*math.cos(a),.5*math.cos(t),.5*math.sin(t)*math.sin(a)))
    for r in range(rings):
        for s in range(n):
            a=r*n+s;b=r*n+(s+1)%n;f.append((a,b,b+n,a+n))
    return v,f
def cylinder():
    n=16;v=[(x,.5*math.cos(i*2*math.pi/n),.5*math.sin(i*2*math.pi/n)) for x in (-.5,.5) for i in range(n)]
    return v,[tuple(range(n-1,-1,-1)),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
shapes={'Block':cube(),'Wedge':cube(True),'Ball':sphere(),'Cylinder':cylinder()};groups={}
for p in data['parts']:
    if p['alpha']>=.95 or p['name']=='SeaBed':continue
    key=(tuple(p['color']),p['material'],p['name']=='Lillebaelt');group=groups.setdefault(key,{'v':[],'f':[]})
    vertices,faces=shapes[p['shape']];start=len(group['v']);mat=p['matrix'];sx,sy,sz=p['size'];px,py,pz=p['pos']
    for x,y,z in vertices:
        x*=sx;y*=sy;z*=sz
        wx=px+mat[0]*x+mat[1]*y+mat[2]*z;wy=py+mat[3]*x+mat[4]*y+mat[5]*z;wz=pz+mat[6]*x+mat[7]*y+mat[8]*z
        group['v'].append((wx,-wz,wy))
    group['f'].extend(tuple(start+i for i in face) for face in faces)
for (color,material,water),group in groups.items():
    mesh=bpy.data.meshes.new('TownGeometry');mesh.from_pydata(group['v'],[],group['f']);mesh.update()
    obj=bpy.data.objects.new(material,mesh);bpy.context.collection.objects.link(obj)
    mat=bpy.data.materials.new(str(color));mat.diffuse_color=tuple(c/255 for c in color)+(1,);mat.use_nodes=True
    bsdf=mat.node_tree.nodes.get('Principled BSDF');bsdf.inputs['Base Color'].default_value=mat.diffuse_color;bsdf.inputs['Roughness'].default_value=.25 if water else .82
    if material=='neon':bsdf.inputs['Emission Color'].default_value=mat.diffuse_color;bsdf.inputs['Emission Strength'].default_value=.9
    obj.data.materials.append(mat)
for i in range(3):
    bpy.ops.mesh.primitive_cone_add(vertices=7,radius1=2.2-i*.45,radius2=.1,depth=5-i,location=(i*.5,0,3.8+i))
    mat=bpy.data.materials.new('Fire');mat.diffuse_color=(1,.32+i*.17,.05,1);bpy.context.object.data.materials.append(mat)
bpy.ops.object.light_add(type='AREA',location=(-140,-170,350));bpy.context.object.data.energy=600000;bpy.context.object.data.shape='DISK';bpy.context.object.data.size=240
bpy.ops.object.light_add(type='SUN');bpy.context.object.rotation_euler=(math.radians(22),math.radians(-18),math.radians(-24));bpy.context.object.data.energy=2;bpy.context.object.data.angle=.25
bpy.ops.object.camera_add(location=(400,-530,465));camera=bpy.context.object
camera.rotation_euler=(Vector((-35,30,0))-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=625;camera.data.clip_end=4000
scene=bpy.context.scene;scene.camera=camera;scene.render.engine='CYCLES';scene.cycles.samples=64;scene.cycles.use_denoising=False
scene.world.color=(.42,.5,.55);scene.render.resolution_x=1500;scene.render.resolution_y=1120;scene.render.resolution_percentage=100
scene.view_settings.view_transform='AgX';scene.render.image_settings.file_format='PNG';scene.render.filepath=str(ROOT/'Fredericia_Map_Preview.png')
bpy.ops.render.render(write_still=True)
