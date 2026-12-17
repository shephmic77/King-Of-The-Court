"""Blender --background --python-exit-code 1 -P export_player.py -- chimp
Export only from the artist's saved file. All batching occurs in memory."""
from pathlib import Path
from collections import defaultdict
import bpy, sys
base=Path(__file__).resolve().parent
root=base.parents[1]
hybrid=sys.argv[-1]=='hybrid'
species='chimp' if hybrid else sys.argv[-1]
count={'chimp':23,'leopard':38,'gorilla':26}[species]
src=base/(species+'_court.blend')
bpy.ops.wm.open_mainfile(filepath=str(src))
rig,=[o for o in bpy.context.scene.objects if o.type=='ARMATURE']
assert len(rig.data.bones)==count
batches=defaultdict(list)
verts=0
for part in bpy.context.scene.objects:
    if part.type!='MESH' or part.hide_render: continue
    # The hybrid retains the skeleton and the neck. Only rigid head parts are omitted.
    if hybrid and len(part.vertex_groups)==1 and part.vertex_groups[0].name=='Head':
        part.hide_render=True
        continue
    if hybrid and part.name.startswith('Torso and neck'):
        # End the neck beneath the billboard jaw even in a deep lean.
        for vertex in part.data.vertices:
            co=vertex.co
            if co.z>1.4:
                co.z=1.4+(co.z-1.4)*.57
                co.y*=.73
    assert part.find_armature()==rig and part.data.uv_layers,part.name
    assert all(v.groups for v in part.data.vertices),part.name
    verts+=len(part.data.vertices)
    batches[tuple(m.name for m in part.data.materials)].append(part)
print('SOURCE',src.name,count,'bones',verts,'vertices',len(batches),'material groups')
rig.data.pose_position='REST'
for names,parts in batches.items():
    bpy.ops.object.select_all(action='DESELECT')
    for part in parts:
        part.select_set(True)
        bpy.context.view_layer.objects.active=part
        for mod in list(part.modifiers):
            if mod.type=='SUBSURF':
                bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.context.view_layer.objects.active=parts[0]
    if len(parts)>1: bpy.ops.object.join()
    parts[0].name='Court '+names[0]
    parts[0].data.update()
    parts[0].data.validate()
    assert not parts[0].data.validate(),names
dst=root/'assets/characters'/('chimpanzee/number20.glb' if species=='chimp' else species+'.glb')
if hybrid:
    dst=dst.with_name("illustrated.glb")
    # Map the illustrated inner arm and lower leg panels to bind coordinates.
    # Preserve the original UV unwrap on the master. glTF converts V to top-down.
    for obj in bpy.context.scene.objects:
        if obj.type!='MESH' or obj.hide_render:continue
        mesh=obj.data
        if mesh.materials[0].name not in ('Espresso fur','Sable'):continue
        uv=mesh.uv_layers[0]
        for loop in mesh.loops:
            p=mesh.vertices[loop.vertex_index].co
            x,z=abs(p.x),p.z
            if z<.58 and x<.36:
                u=max(-1,min(1,(x-.16)/.084))
                px,py=161+u*11,344-max(0,min(1,(z-.19)/.3))*68
            else:
                h=max(0,min(1,(1.37-z)/.72))
                u=max(-1,min(1,(x-(.26+h*.36))/.111))
                px,py=145-22*h-14*u,102+108*h
            uv.data[loop.index].uv=(px/1254.,1.-py/1254.)
result=bpy.ops.export_scene.gltf(filepath=str(dst),export_vertex_color='ACTIVE' if species=='leopard' else 'MATERIAL',export_format='GLB',export_apply=True,export_animations=False,export_yup=True,export_skins=True,use_renderable=True)
assert 'FINISHED' in result
