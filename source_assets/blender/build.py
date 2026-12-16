"""Build the editable skinned chimp. Blender 5.3, meters, Z up, facing -Y."""
import bpy, math, sys, os
from mathutils import Vector
from math import sin,cos,pi
from pathlib import Path
base=Path(__file__).resolve().parent
root=base.parents[1]
species=sys.argv[-1] if '--' in sys.argv else 'chimp'
assert species in ('chimp','leopard','gorilla')
number={'chimp':'20','leopard':'15','gorilla':'36'}[species]
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(name,c):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    col=[(v/255.)**2.2 for v in bytes.fromhex(c)]+[1]
    m.diffuse_color=col
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Base Color'].default_value=col
    p.inputs['Roughness'].default_value=.83
    return m
fur=mat('Espresso fur','241E1D')
dark=mat('Guard hair','1C191D')
sable=mat('Sable','342A27')
palm=mat('Warm umber','845032')
skin=mat('Knuckles','905838')
jersey=mat('Mesh charcoal','252326')
pants=mat('Graphite twill','322F31')
trim=mat('Bone piping','C6AF93')
black=mat('Rubber','19191C')
grey=mat('Suede','454141')
stitch=mat('Bindings','C3AA92')
amber=mat('Burnished gold','DF903C')
bones={}
def bone(n,h,t,parent=None):
    bones[n]=(Vector(h),Vector(t),parent)
bone('Pelvis',(0,0,.77),(0,0,.97))
bone('Chest',(0,0,.97),(0,-.045,1.38),'Pelvis')
bone('Head',(0,-.045,1.38),(0,-.085,1.82),'Chest')
def weight(o,w):
    if type(w)==str:w={w:1}
    for k,v in w.items():
        o.vertex_groups.new(name=k).add(list(range(len(o.data.vertices))),v,'REPLACE')
def make(name,vs,fs,m,weights,sub=1):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vs,[],fs)
    mesh.update()
    o=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(o)
    mesh.materials.append(m)
    for p in mesh.polygons:p.use_smooth=True
    if isinstance(weights,list):
        groups={}
        for i,ww in enumerate(weights):
            if isinstance(ww,str):ww={ww:1}
            for k,v in ww.items():
                if k not in groups:groups[k]=o.vertex_groups.new(name=k)
                if v>0:groups[k].add([i],v,'REPLACE')
    else:weight(o,weights)
    if sub:
        mod=o.modifiers.new('Silhouette subdivision','SUBSURF')
        mod.levels=mod.render_levels=2 if name.startswith(('Sleeveless arm','Palm ','Leg ','Jersey','Torso and neck','Shorts panel')) else sub
    return o
def loft(n,rows,m,w,N=20,detail=None,cap=True,sub=1):
    # Ordered from bottom to top. Each row carries a local cross-section and blend.
    vs=[];fs=[];ws=[]
    for j,(z,x,y,rx,ry) in enumerate(rows):
        for i in range(N):
            a=2*pi*i/N
            p=(x+rx*sin(a),y-ry*cos(a),z)
            vs.append(detail(*p,a,j) if detail else p)
            ws.append(w(z) if callable(w) else w)
            if j:
                k=(j-1)*N+i;l=(j-1)*N+(i+1)%N
                fs.append((k,l,l+N,k+N))
    if cap:fs.extend([tuple(reversed(range(N))),tuple(range(len(vs)-N,len(vs)))])
    return make(n,vs,fs,m,ws,sub)
def tube(n,points,r,m,w,N=8):
    vs=[];fs=[];ws=[]
    pts=list(map(Vector,points))
    for j,p in enumerate(pts):
        t=(pts[min(j+1,len(pts)-1)]-pts[max(0,j-1)]).normalized()
        if not j: u=t.orthogonal().normalized()
        u=(u-u.dot(t)*t).normalized();v=t.cross(u)
        for i in range(N):
            a=2*pi*i/N
            vs.append(p+(cos(a)*u+sin(a)*v)*(r[j] if type(r)==list else r))
            ws.append(w(p.z) if callable(w) else w)
            if j:
                k=(j-1)*N+i;l=(j-1)*N+(i+1)%N
                fs.append((k,l,l+N,k+N))
    fs.extend([tuple(reversed(range(N))),tuple(range(len(vs)-N,len(vs)))])
    return make(n,vs,fs,m,ws)
def blend(a,b,t):
    t=max(0,min(1,t));t=t*t*(3-2*t)
    return {a:1-t,b:t}
def torso(z):return blend('Pelvis','Chest',(z-.82)/.31)
def center(rows):return [(z,0,y,xr,yr) for z,y,xr,yr in rows]
def cloth(x,y,z,a,i):
    ripple=.0045*sin(10*a+z*7)+.003*cos(17*a-z*8)
    return x+ripple*sin(a),y-ripple*cos(a),z+.005*sin(3*a+i*.7)
loft('Torso and neck',center([(.77,0,.16,.134),(.92,0,.161,.121),(1.16,-.02,.217,.145),(1.29,-.024,.276,.143),(1.34,-.02,.262,.127),(1.4,-.01,.161,.125),(1.47,-.065,.099,.11),(1.57,-.08,.114,.11)]),fur,torso,28)
loft('Jersey',center([(.803,0,.183,.151),(.823,0,.204,.159),(.851,0,.202,.164),(.878,0,.215,.162),(.891,0,.193,.151),(.946,0,.192,.145),(1.04,-.009,.188,.147),(1.165,-.019,.235,.172),(1.22,-.027,.247,.179),(1.285,-.028,.251,.17),(1.35,-.017,.239,.143),(1.387,-.016,.205,.113),(1.4,-.013,.126,.101)]),jersey,torso,40,cloth)
loft('Waistband',center([(.75,0,.206,.16),(.792,0,.21,.161),(.83,0,.195,.159),(.855,0,.2,.154)]),black,'Pelvis',32)
loft('Shorts yoke',center([(.586,.01,.188,.114),(.639,.008,.215,.135),(.706,.014,.229,.144),(.8,.004,.217,.169),(.822,.002,.2,.154)]),pants,'Pelvis',36,cloth)
# Use the same sectional weights as the shirt so the side inserts flex with the torso.
for d in (-1,1):
    rows=[(.852,.206,0,.164),(.896,.197,0,.155),(.95,.195,0,.15),(1.04,.194,-.009,.15),(1.16,.237,-.019,.173),(1.21,.246,-.025,.18)]
    vs=[];ws=[];fs=[]
    for j,(z,rx,y,ry) in enumerate(rows):
        for i in range(7):
            a=(i-3)*(.165 if j<3 else .122)
            vs.append((d*(rx+.004)*cos(a),y+ry*sin(a),z))
            ws.append(torso(z))
            if i and j:
                k=j*7+i
                face=(k-8,k-7,k,k-1)
                fs.append(face if d>0 else face[::-1])
    make('Ribbed side insert',vs,fs,grey,ws)
    for edge in (-1,1):
        tube('Side piping',[vs[k*7+(0 if edge<0 else 6)] for k in range(len(rows))],.006,stitch,torso)
    tube('Jersey fold',[(d*.178,-.076,.946),(d*.127,-.119,.927),(d*.061,-.148,.904)],[.002,.009,.001],black,torso)
# Small embroidered crown on the front and below the back collar.
for x,y,z in [(.135,-.181,1.226),(0,.151,1.24)]:
    tube('Crown patch',[(x+u,y,z+v) for u,v in [(-.034,.013),(-.024,-.016),(.024,-.016),(.034,.013),(.014,.002),(0,.023),(-.014,.002),(-.034,.013)]],.005,amber,'Chest')
# Curved varsity applique, quads conform to the chest.
for face in [-1,1]:
    for digit,x0 in zip(number,[-.057,.057]):
        # Flat ink bands follow the jersey section instead of raised cord lettering.
        bands=[(-.04,.04,.042,.068),(-.04,.04,-.068,-.042)]
        bands+= [(-.04,-.014,-.046,.046),(.014,.04,-.046,.046)] if digit=='0' else [(.014,.04,0,.046),(-.04,.04,-.013,.013),(-.04,-.014,-.046,0)]
        if species!='chimp':
            bars=[(-.039,.039,.047,.068),(.016,.039,.0,.052),(.016,.039,-.051,0),(-.039,.039,-.068,-.047),(-.039,-.016,-.051,0),(-.039,-.016,0,.052),(-.039,.039,-.011,.011)]
            bands=[bars[i] for i in {'1':[1,2],'5':[0,5,6,2,3],'3':[0,1,2,3,6],'6':[0,5,6,4,3,2]}[digit]]
            if digit=='1':bands=[(-.012,.012,-.068,.068),(-.03,0,.043,.068),(-.03,.03,-.068,-.05)]
        for x1,x2,z1,z2 in bands:
            vs=[]
            for z in [z1,z2]:
                for j in range(6):
                    x=(x0+x1+(x2-x1)*j/5+.024*z)*(-face)
                    y=-.016-z*.099+face*(.175+z*.186-x*x*1.48)
                    vs.append((x,y,z+1.12))
            make('Varsity '+number,vs,[(k,k+1,k+7,k+6) for k in range(5)],trim,'Chest',0)
    for d in [-1,1]:
        tube('Neck piping',[(-.008*d,face*.175-.03,1.23 if face<0 else 1.307),(.064*d,face*.165-.027,1.27 if face<0 else 1.32),(.135*d,face*.115-.018,1.349),(.15*d,face*.069-.013,1.389),(.148*d,-.014,1.397)],.014,trim,'Chest')
for d,s in [(-1,'R'),(1,'L')]:
    hip='Thigh_'+s;shin='Shin_'+s;shoe='Shoe_'+s
    upper='Arm_'+s;lower='Forearm_'+s;hand='Hand_'+s
    bone(hip,(d*.124,0,.773),(d*.153,-.047,.436),'Pelvis')
    bone(shin,(d*.153,-.047,.436),(d*.175,0,.119),hip)
    bone(shoe,(d*.175,0,.119),(d*.175,-.204,.065),shin)
    bone(upper,(d*.249,-.012,1.29),(d*.48,.007,.948),'Chest')
    bone(lower,(d*.48,.007,.948),(d*.637,-.062,.6),upper)
    bone(hand,(d*.637,-.062,.6),(d*.668,-.084,.475),lower)
    def side(rows):return [(z,x*d,y,r,t) for z,x,y,r,t in rows]
    def leg(z):return blend(shin,hip,(z-.37)/.13) if z<.65 else blend(hip,'Pelvis',(z-.65)/.16)
    def arm(z):
        if z>1.24:return blend(upper,'Chest' if species=='chimp' else 'Clavicle_'+s,(z-1.24)/.23)
        if z<.67:return blend(hand,lower,(z-.55)/.105)
        return blend(lower,upper,(z-.872)/.155)
    loft('Leg '+s,side([(.11,.175,0,.045,.05),(.21,.171,.013,.048,.059),(.283,.169,.012,.076,.09),(.34,.161,.004,.073,.083),(.39,.153,-.028,.055,.062),(.426,.152,-.046,.063,.075),(.456,.15,-.05,.071,.079),(.494,.15,-.04,.072,.086),(.59,.142,-.021,.101,.119),(.68,.129,.013,.108,.122),(.76,.122,.01,.103,.133)]),fur,leg)
    loft('Shorts panel '+s,side([(.493,.148,-.04,.119,.133),(.505,.147,-.04,.122,.134),(.542,.146,-.035,.117,.132),(.617,.128,-.01,.137,.152),(.716,.108,.005,.139,.175),(.795,.102,0,.115,.163),(.806,.103,0,.11,.145)]),pants,leg,28,cloth)
    loft('Ivory hem '+s,side([(.481,.149,-.04,.119,.133),(.486,.149,-.04,.122,.137),(.509,.147,-.04,.124,.138),(.515,.147,-.04,.124,.137)]),trim,leg,28,cap=False)
    tube('Side seam',[(d*.268,-.04,.5),(d*.26,-.03,.6),(d*.25,-.007,.72),(d*.219,0,.805)],.009,stitch,leg)
    loft('Sleeveless arm '+s,side([(.55,.647,-.068,.046,.055),(.599,.637,-.062,.048,.063),(.638,.622,-.052,.055,.066),(.716,.586,-.045,.07,.082),(.782,.56,-.03,.083,.096),(.815,.546,-.022,.091,.101),(.86,.523,-.009,.088,.093),(.902,.498,0,.075,.077),(.934,.484,.01,.069,.073),(.954,.477,.015,.073,.077),(.984,.457,.01,.081,.088),(1.05,.415,-.007,.092,.103),(1.123,.376,-.018,.101,.104),(1.18,.34,-.022,.096,.104),(1.214,.322,-.022,.106,.109),(1.252,.306,-.019,.122,.121),(1.306,.281,-.013,.123,.125),(1.355,.257,-.007,.109,.097),(1.383,.238,0,.066,.054),(1.39,.232,.002,.02,.02)]),fur,arm,24)
    tube('Armhole',[(d*.206,-.113,1.135),(d*.219,-.135,1.235),(d*.214,-.127,1.31),(d*.202,-.093,1.38),(d*.2,-.008,1.393),(d*.208,.072,1.37),(d*.219,.101,1.266),(d*.211,.083,1.167)],.013,trim,'Chest')
    for j in range(8):
        z=.755+j*.019;x=.538+(.823-z)*.46
        tube('Forearm tuft',[(d*(x+.007),-.047+.012*j,z+.056),(d*(x+.048),-.055+.012*j,z),(d*(x+.112),-.058+.012*j,z-.055-.01*(j%3))],[.019,.026,.001],dark if j%3 else fur,arm,6)
    for j in range(5):
        x=.346+.014*j
        y=-.088+.031*j
        z=1.251-.023*j
        tube('Shoulder tuft',[(d*x,y,z+.05),(d*(x+.049),y,z),(d*(x+.076),y,z-.064)],[.016,.029,.001],dark if j%2 else fur,arm,7)
    # Directional strands follow the deltoid into the upper arm.
    for j in range(11):
        x=.247+.014*j
        y=-.012-.12*math.sqrt(max(.08,1-((x-.29)/.132)**2))
        z=1.305-.012*cos(j*1.1)
        tube('Deltoid grain',[(d*(x-.024),y+.026,z+.043),(d*x,y-.002,z),(d*(x+.021),y-.004,z-.039),(d*(x+.052),y+.014,z-.09-.015*sin(j))],[.001,.004,.006,.0006],dark if j%2 else sable,arm,6)
    # Tapered wisps follow the forearm volume and wrap around the wrist.
    for j in range(24):
        a=2*pi*j/24
        z=.827+.038*sin(j*2.31)
        pts=[]
        for t,r in [(0,.081),(.32,.095),(.64,.091),(1,.082)]:
            h=z-.144*t
            pts.append((d*(.554+.476*(.82-h)+r*cos(a+.17*t)), -.024-.22*(.82-h)+r*sin(a+.17*t),h))
        tube('Sleeve fur',pts,[.001,.009,.006,.0004],sable if j%4==0 else dark,arm,6)
    # Layered forearm guard hairs catch the backlight on the silhouette.
    for j in range(7):
        z=.717+.024*j
        x=.59-(z-.717)*.48
        y=-.069-.016*sin(j*1.67)
        tube('Wrist lock',[(d*(x+.015),y,z+.035),(d*(x+.068),y,z),(d*(x+.097),y-.009,z-.068-.012*cos(j))],[.016,.024,.001],dark if j%3==0 else fur,arm,7)
    loft('Palm '+s,side([(.452,.672,-.084,.044,.073),(.488,.674,-.085,.055,.091),(.528,.665,-.079,.054,.084),(.578,.648,-.065,.046,.06),(.612,.631,-.052,.039,.052)]),palm,arm)
    for j in range(4):
        y=-.151+.044*j
        h=.108-.013*abs(j-1)-.014*(j==3)
        pts=[(d*.671,y,.501),(d*.679,y,.46),(d*.673,y-.006,.441),(d*.653,y-.009,.456-h*.69),(d*.634,y-.003,.46-h),(d*.629,y,.455-h)]
        digit='Digit'+str(j)+'_'+s
        bone(digit,(d*.675,y,.457),(d*.634,y-.003,.46-h),hand)
        tube('Finger '+s+str(j),pts,[.015,.022,.019,.017,.016,.009],skin,lambda z:blend(hand,digit,(.477-z)/.044),10)
    tube('Opposable thumb '+s,[(d*.64,-.13,.554),(d*.608,-.153,.506),(d*.598,-.17,.487),(d*.592,-.166,.454)],[.029,.027,.021,.015],skin,hand,10)
    # Fine calf guard hairs taper down toward the socks.
    for j in range(16):
        a=j*pi/8
        pts=[]
        for z,rad,depth in [(.365,.054,0),(.329,.078,.005),(.298,.081,.011),(.255-.014*cos(j),.072,.014)]:
            pts.append((d*(.166+cos(a)*rad),depth+sin(a)*rad*1.12,z))
        tube('Calf grain',pts,[.0005,.006,.005,.0004],dark if j%4 else sable,shin,6)
    # Double braid and narrow piping along the outside of the shorts.
    tube('Shorts piping',[(d*.245,-.114,.515),(d*.247,-.106,.564),(d*.233,-.109,.65),(d*.199,-.128,.79)],.008,trim,leg)
    tube('Shorts braid',[(d*.255,-.094,.517),(d*.259,-.086,.564),(d*.247,-.084,.65),(d*.21,-.078,.79)],.012,black,leg)
    loft('Gold hem '+s,side([(.523,.147,-.037,.124,.138),(.533,.147,-.037,.123,.138)]),amber,leg,28,cap=False,sub=0)
    loft('Sock '+s,side([(.095,.175,0,.054,.061),(.146,.175,0,.059,.067),(.2,.172,.009,.056,.063),(.208,.172,.009,.055,.061)]),trim,shin,20)
    tube('Heel pull',[(d*.175,.076,.106),(d*.175,.093,.177),(d*.175,.072,.206),(d*.175,.049,.165)],.012,amber,shoe)
    tube('Shoe flash',[(d*.275,-.119,.073),(d*.273,-.045,.082),(d*.253,.048,.132)],[.003,.014,.007],trim,shoe)
    loft('Outsole '+s,side([(.01,.175,-.081,.094,.164),(.012,.175,-.081,.1,.172),(.04,.175,-.081,.103,.176),(.053,.175,-.08,.101,.172)]),trim,shoe,28)
    loft('High top '+s,side([(.041,.175,-.08,.101,.172),(.067,.175,-.082,.1,.17),(.091,.175,-.082,.09,.161),(.11,.175,-.041,.083,.129),(.15,.175,-.004,.071,.087),(.184,.175,0,.073,.081),(.19,.175,0,.067,.075)]),black,shoe,28)
    for j in range(3):
        z=.148+.015*j
        tube('Ankle ridge',[(d*.104,.012,z),(d*.175,.09,z),(d*.246,.012,z)],.009,grey,shoe)
    for j in range(4):
        y=-.17+.024*j;z=.098+.014*j
        for k in (-1,1):
            tube('Lace',[(d*.128,y-.009*k,z-.001*k),(d*.175,y-.005,z+.011),(d*.221,y+.009*k,z+.008*k)],.0048,trim,shoe)
    for k in [-1,1]:
        tube('Shoe panel',[(d*.175+k*.086,-.128,.062),(d*.175+k*.098,-.066,.072),(d*.175+k*.078,.026,.126)],[.006,.018,.008],grey,shoe)
# Save the editable control edges for an orthographic topology inspection.
import json
edges=[]
for ob in bpy.context.scene.objects:
    if ob.type!='MESH' or not ob.name.startswith(('Sleeveless','Leg ','Jersey','Shorts','Palm','High top','Finger')):continue
    for edge in ob.data.edges:
        pair=[ob.data.vertices[i].co for i in edge.vertices]
        if sum(v.y for v in pair)>.015:continue
        edges.append([[round(v.x,5),round(v.z,5),round(-v.y,5)] for v in pair])
if species=='chimp': (root/'development'/'screenshots'/'character'/'cage.json').write_text(json.dumps(edges,separators=(',',':')))
before=set(bpy.context.scene.objects)
exec(compile((base/'head.py').read_text(encoding='utf-8-sig'),'head.py','exec'),globals())
if species=='chimp':build_head()
else:exec(compile((base/'roster.py').read_text(encoding='utf-8-sig'),'roster.py','exec'),globals())
for o in set(bpy.context.scene.objects)-before:
    if species=='chimp' and o.type=='MESH':
        # Narrow the face and soften the oversized head against the shoulders.
        for vert in o.data.vertices:
            v=vert.co
            v.x*=.855
            v.y=-.077+(v.y+.066)*.885
            v.z=1.45+(v.z-1.45)*.905
        weight(o,'Head')
# Retarget the bind cage and its pivots together. The guard carries the hips
# higher, the center has a wider base and substantially longer forearms.
if species!='chimp':
    def reshape(p):
        if cat:
            p.z+=.044*max(0,min(1,(p.z-.22)/.54))*max(0,min(1,(1.38-p.z)/.52))
        else:
            p.z-=.085*max(0,min(1,(abs(p.x)-.39)/.19))*max(0,min(1,(1.06-p.z)/.46))
            if p.z<.85 and abs(p.x)<.36:
                p.x+=.019*max(-1,min(1,p.x/.10))*min(1,(.85-p.z)/.11)
    for obj in bpy.context.scene.objects:
        if obj.type=='MESH':
            for v in obj.data.vertices:reshape(v.co)
    for h,t,_ in bones.values():
        reshape(h)
        reshape(t)
    for d,s in [(-1,'R'),(1,'L')]:
        pivot=Vector((d*(.261 if cat else .318),-.012,1.29))
        elbow=Vector((d*(.465 if cat else .511),.007,.96 if cat else .922))
        wrist=bones['Hand_'+s][0]
        bone('Clavicle_'+s,(d*.054,0,1.263),pivot,'Chest')
        bone('Arm_'+s,pivot,elbow,'Clavicle_'+s)
        bone('Forearm_'+s,elbow,wrist,'Arm_'+s)
        for j in range(4):
            h,t,_=bones['Digit'+str(j)+'_'+s]
            for point in (h,t):
                point.z=.56+(point.z-.56)*.82 if cat else .485+(point.z-.485)*1.08
    if not cat:
        bone('Nape',(0,-.033,1.302),(0,-.066,1.38),'Chest')
        bone('Head',(0,-.066,1.38),(0,-.10,1.82),'Nape')
# Parent-first order is required when constructing Blender edit bones.
def depth(key):
    parent=bones[key][2]
    return 0 if not parent else 1+depth(parent)
bones=dict(sorted(bones.items(),key=lambda pair:depth(pair[0])))
rig_name={'chimp':'RiverGuard20','leopard':'AlpineWing15','gorilla':'Silverback36'}[species]
rigdata=bpy.data.armatures.new(rig_name+'Skeleton')
rig=bpy.data.objects.new(rig_name,rigdata)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
for n,(h,t,parent) in bones.items():
    b=rigdata.edit_bones.new(n);b.head=h;b.tail=t
    if parent:b.parent=rigdata.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')
for o in list(bpy.context.scene.objects):
    if o.type!='MESH':continue
    assert len(o.vertex_groups)>0,o.name
    mod=o.modifiers.new('Athletic rig','ARMATURE')
    mod.object=rig;o.parent=rig
    mod.use_deform_preserve_volume=True
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(base/('number20_river.blend' if species=='chimp' else species+'.blend')))
# Keep editable parts in the saved source. Batch identical materials in memory for export.
from collections import defaultdict
batches=defaultdict(list)
for part in list(bpy.context.scene.objects):
    if part.type=='MESH':
        batches[part.data.materials[0].name].append(part)
for name,parts in batches.items():
    if len(parts)<2:continue
    bpy.ops.object.select_all(action='DESELECT')
    for part in parts:
        part.select_set(True)
        bpy.context.view_layer.objects.active=part
        for mod in list(part.modifiers):
            if mod.type=='SUBSURF':
                bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join()
    parts[0].name='Kit '+name
    parts[0].data.validate()
    parts[0].data.update()
    assert not parts[0].data.validate(), name
if species=='leopard':
    for part in bpy.context.scene.objects:
        if part.type!='MESH' or part.data.materials[0].name!='Coat':continue
        attr=part.data.color_attributes.new(name='Rosettes',type='FLOAT_COLOR',domain='POINT')
        part.data.color_attributes.active_color=attr
        for v in part.data.vertices:
            x,y,z=v.co
            a=sin(56*x+26*y+1.16*cos(z*38))
            b=cos(68*z+19*x+.83*sin(43*y))
            value=.041 if a*b>.42 and (z<1.45 or y>-.09) and y<.23 else 1.
            attr.data[v.index].color=(value,value,value,1)
bpy.ops.export_scene.gltf(filepath=str(root/'assets/characters'/('chimpanzee/number20.glb' if species=='chimp' else species+'.glb')),export_vertex_color='ACTIVE' if species=='leopard' else 'MATERIAL',export_format='GLB',export_apply=True,export_animations=False,export_yup=True,export_skins=True)
