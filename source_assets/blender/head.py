"""Run It Back. Construct the head in bind space, dimensions in metres."""
import bpy, bmesh
from math import sin, cos, pi, exp, sqrt
from mathutils import Vector

def build_head():
    palette = dict(fur="211d1d",deep="141215",lit="342b28",mid="282122",
                   skin="996345",glow="AF7551",light="bd865b",shade="673924",
                   socket="592e21",line="30191a",ear="91533c",white="C39F77",
                   iris="A8632B",black="150e10",spark="fff6e1")
    mats={}
    for key,h in palette.items():
        m=bpy.data.materials.new("Chimp • "+key)
        m.use_nodes=True
        c=tuple((int(h[j:j+2],16)/255)**2.2 for j in [0,2,4])+(1.,)
        m.diffuse_color=c
        bs=m.node_tree.nodes.get("Principled BSDF")
        bs.inputs["Base Color"].default_value=c
        bs.inputs["Roughness"].default_value=.29 if key in ("black","iris","spark") else .81
        mats[key]=m
    # Local coordinates in mm with positive depth projecting towards the viewer.
    def rings(name,mat,rows):
        n=len(rows[0])
        v=[(x*.001,-y*.001,z*.001) for row in rows for x,y,z in row]
        faces=[(k+j,k+(j+1)%n,k+n+(j+1)%n,k+n+j)
               for k in range(0,len(v)-n,n) for j in range(n)]
        faces += [tuple(range(n)), tuple(range(len(v)-n,len(v)))]
        data=bpy.data.meshes.new(name)
        data.from_pydata(v,[],faces)
        bm=bmesh.new()
        bm.from_mesh(data)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        bm.to_mesh(data)
        bm.free()
        data.materials.append(mats[mat])
        for f in data.polygons: f.use_smooth=True
        obj=bpy.data.objects.new(name,data)
        bpy.context.collection.objects.link(obj)
        # Round the sculpted forms while retaining crisp, tapered crease lines.
        if name not in ("Mouth crease","Nostril","Catchlight","Brow accent","Expression crease","Cheek line"):
            sub=obj.modifiers.new("Soft silhouette","SUBSURF")
            sub.levels=sub.render_levels=1
        return obj
    def loft(name,mat,profile,n=32,shape=None):
        rows=[]
        for z,x,y,w,r in profile:
            row=[]
            for j in range(n):
                a=2*pi*j/n
                xx=x+w*sin(a)
                yy=y+r*cos(a)
                if shape and cos(a)>0: yy+=shape(xx,z)*cos(a)
                row.append((xx,yy,z))
            rows.append(row)
        rings(name,mat,rows)
    def oval(name,mat,x,y,z,w,r,h,n=16):
        loft(name,mat,[(z+h*sin(t),x,y,w*cos(t),r*cos(t))
             for t in [-1.52,-1.2,-.85,-.48,0,.48,.85,1.2,1.52]],n)
    def stroke(name,mat,p,ratio=1,n=9):
        rows=[]
        pts=[Vector(q[:3]) for q in p]
        u=Vector((0,1,0))
        if abs((pts[-1]-pts[0]).normalized().dot(u))>.85: u=Vector((1,0,0))
        for i,pt in enumerate(pts):
            d=(pts[min(i+1,len(p)-1)]-pts[max(i-1,0)]).normalized()
            b=d.cross(u).normalized()
            u=b.cross(d).normalized()
            rows.append([pt+(u*cos(2*pi*j/n)*ratio+b*sin(2*pi*j/n))*p[i][3] for j in range(n)])
        rings(name,mat,rows)
    loft("Cranium","fur",[(1452,0,93,55,75),(1475,0,113,102,122),(1510,0,110,142,157),
         (1550,0,94,172,177),(1610,0,80,196,189),(1680,0,72,200,196),
         (1740,0,76,195,193),(1790,0,77,180,175),(1832,0,80,148,141),
         (1863,0,80,98,98),(1877,0,82,40,41),(1879,0,82,4,5)])
    def features(x,z):
        # Recessed orbits and bridge, projecting zygomatic arches.
        return -29*exp(-((abs(x)-65)/44)**2-((z-1725)/23)**2)+14*exp(-(x/30)**2-((z-1700)/54)**2)
    loft("Facial mask","skin",[(1555,0,215,70,76),(1590,0,223,105,80),
         (1630,0,228,119,86),(1668,0,220,141,87),(1686,0,220,150,83),
         (1697,0,218,151,82),(1710,0,216,149,85),(1725,0,216,150,87),
         (1740,0,217,150,86),(1754,0,218,152,88),(1768,0,216,151,87),
         (1784,0,206,142,78),(1800,0,201,123,66),(1817,0,194,95,55),
         (1828,0,189,58,44),(1831,0,183,12,23)],48,features)
    loft("Muzzle and chin","glow",[(1487,0,272,32,41),(1495,0,272,63,55),
         (1512,0,276,87,66),(1531,0,279,101,76),(1552,0,282,110,81),
         (1564,0,283,113,81),(1572,0,283,114,77),(1581,0,284,115,82),
         (1598,0,284,114,83),(1624,0,279,110,83),(1648,0,275,91,80),
         (1664,0,274,70,71),(1676,0,269,33,45)],40)
    def mouth(t):
        return (t*97,365-35*t*t,1572+8*t*t+7*t**3,3.1-1.6*abs(t))
    stroke("Mouth crease","line",[mouth(i/10) for i in range(-10,11)],1.2)
    loft("Nasal pad","skin",[(1642,0,339,8,16),(1652,0,341,29,20),(1666,0,344,49,23),
        (1678,0,341,50,23),(1690,0,333,34,19),(1704,0,310,19,19)],24)
    for d in (-1,1):
        def curve(name,mat,pts,ratio=1,n=9):
            stroke(name,mat,[(d*x,y,z,r) for x,y,z,r in pts],ratio,n)
        # The swept lower jaw breaks into short tapered strands below the chin.
        for j in range(14):
            x=5+j*7.3
            z=1492+.0037*x*x
            y=310-.004*x*x
            curve("Jaw fringe",["deep","fur","mid","lit"][j%4],[(x,y-9,z+9,.7),(x+1,y,z+2,5),(x+3,y-2,z-9,4),(x+6,y-17,z-21+6*cos(j),.45)],.68,5)
        curve("Lip return","shade",[(71,345,1576,.7),(85,337,1578,1.4),(96,324,1572,1),(99,318,1565,.2)])
        curve("Nasal crease","shade",[(36,349,1651,.6),(51,342,1642,1.1),(66,336,1636,.3)])
        curve("Nostril","line",[(10,363,1657,1),(16,365,1664,6),(25,363,1671,7),(34,358,1675,3),(39,355,1673,1)],.82)
        oval("Orbit","socket",d*67,265,1722,54,25,29)
        oval("Eye","white",d*66,282,1721,35,16,12)
        oval("Iris","iris",d*59,294,1723,16,7,14)
        oval("Pupil","black",d*58,299,1723,10,4,11)
        oval("Catchlight","spark",d*58-4,303,1729,3.2,2,3.2,10)
        curve("Upper lid","line",[(24,299,1721,1),(38,300,1730,4),(57,301,1736,4),(80,296,1735,5),(98,291,1731,4),(112,277,1721,1)])
        curve("Lower lid","skin",[(25,296,1718,2),(43,295,1709,5),(67,291,1706,7),(86,285,1709,6),(112,270,1721,1)])
        curve("Brow ridge","skin",[(0,301,1762,12),(22,307,1760,19),(55,305,1765,23),(87,292,1771,22),(119,269,1768,19),(143,243,1749,12),(151,220,1724,2)],1.12,14)
        curve("Cheek plane","skin",[(42,296,1697,.2),(62,293,1692,4),(91,281,1695,5),(114,264,1705,2),(131,249,1715,.3)])
        curve("Orbital fold","shade",[(27,293,1711,1),(48,298,1700,2),(76,290,1697,2.1),(97,279,1703,1),(118,264,1716,.4)])
        curve("Lid hood","skin",[(24,297,1726,2),(40,300,1733,7),(65,299,1737,9),(92,289,1734,9),(113,273,1724,2)])
        curve("Brow accent","shade",[(8,319,1755,1),(31,326,1759,3),(63,325,1764,5),(89,314,1769,4),(120,288,1765,2),(142,255,1752,.4)])
        curve("Cheek line","shade",[(64,282,1688,1),(93,274,1693,2),(119,257,1708,.5)])
        # Layer the hairline back from the lifted brow, and taper into the ear.
        for j in range(5):
            x=99+j*11
            curve("Temple sweep",["lit","mid","fur"][j%3],
                  [(x,248-8*j,1780-6*j,2),(x+21,222-8*j,1802-9*j,10),
                   (x+38,159-8*j,1823-11*j,17),(x+51,89-6*j,1827-11*j,12),
                   (x+68,14-6*j,1807-12*j,1)],1.14)
        curve("Brow highlight","glow",[(19,323,1769,1),(49,327,1772,3),
              (82,316,1779,3),(115,293,1776,1)])
        curve("Muzzle fold","shade",[(71,340,1635,1),(92,327,1614,2),
              (99,322,1598,1.5),(103,315,1583,.4)])
        curve("Jaw highlight","light",[(6,360,1559,.5),(36,358,1558,2.5),
              (72,342,1560,.5)])
        # Ear shell with folded helix and bowl.
        rows=[]
        for scale,depth in [(.02,51),(.64,61),(.92,81),(1,103),(.94,122),(.81,134),(.68,128),(.55,110),(.39,103),(.11,102)]:
            row=[]
            for j in range(24):
                a=2*pi*j/24
                x=scale*67*sin(a)*(1+.18*cos(a))
                row.append((d*(213+x+13*scale*cos(a)),depth-.34*x,1687+scale*84*cos(a)))
            rows.append(row)
        rings("Pinna","ear",rows)
        oval("Concha","socket",d*204,118,1681,29,11,38)
        curve("Ear fold","skin",[(193,141,1647,3),(211,134,1665,10),(218,121,1691,8),(235,112,1715,7),(246,108,1716,1)])
        for j in range(6):
            x=144+7*j
            y=214-11*j
            curve("Temple lock",["mid","fur","lit"][j%3],[(x-19,y-14,1798-j*9,8),(x-2,y,1740-j*11,22),(x+6,y+12,1676-j*13,21),(x+18,y+5,1639-j*14,12),(x+41,y-31,1609-j*12,.6)],1.25)
        for j in range(9):
            x=117+5*j
            curve("Cheek tuft",["fur","mid"][j%2],[(x+8,245-6*j,1661,7),(x+7,238-6*j,1602,16),(x-3,238-6*j,1540,12),(x-24,223-5*j,1482+4*j+(j%3)*9,.6)],1.35)
        for j in range(5):
            curve("Nape lock","mid",[(152-21*j,-1-17*j,1685,12),(164-20*j,-12-16*j,1613,30),(150-21*j,-9-16*j,1542,19),(167-24*j,-28-17*j,1490+4*j,1)])
        for j in range(9):
            x=14+12*j
            y=289-.003*x*x
            z=1493+.003*x*x
            curve("Chin lock",["mid","deep","fur"][j%3],[(x,y,z+18,10),(x+3,y+3,z-2,11),(x+7,y-8,z-21-5*sin(2*j),1)],1.2)
        for j in range(18):
            x=110+3.4*j
            y=251-4.7*j
            z=1656+4*j+8*sin(j*2)
            curve("Whisker fringe",["mid","fur","deep","lit"][j%4],[(x+6,y-14,z,1),(x+9,y+4,z-35,6),(x+6,y+5,z-74,5),(x-7+7*sin(j),y-9,z-122-14*sin(j*1.3),.4)],.73,6)
        curve("Expression crease","shade",[(16,311,1779,1),(43,312,1787,2),(77,295,1791,2),(103,277,1787,.5)])
    for j in range(-7,8):
        x=j*20
        z=1847-.0025*x*x+7*sin(j*2.7)
        stroke("Swept crown",["mid","fur","lit","fur"][j%4],[(x,206-abs(j)*6,z-33,9),(x-9,175,z+6,23),(x-3,119,z+32,25),(x+13,64,z+42,19),(x+34,8,z+37,12),(x+29,-79,z+11+(j%4)*7,.6)],1.18)
    for j in range(-7,8):
        x=j*19
        loss=abs(j)*abs(j)*1.55
        stroke("Back sweep",["fur","mid","deep"][j%3],[(x,50,1840-loss,9),(x-6,-36+loss*.53,1829-loss,25),(x+6,-97+loss*.72,1751-loss,29),(x+9,-121+loss*.88,1678-loss,23),(x+18,-115+loss*.79,1611-loss-j%3*15,1)],1.04)
    for j in range(-16,17):
        x=j*8.7
        z=1835-.0027*x*x+6*sin(j*1.8)
        stroke("Hairline",["lit","mid","deep","fur"][j%4],[(x,212-abs(j)*2.3,z-24,.4),(x-8,193,z+3,5),(x-15,167,z+31,7),(x-5,119,z+56,5),(x+25,64,z+70+8*sin(j),.4)],.84,6)
    for j in range(-11,12):
        x=j*12
        z=1856-.0026*x*x+7*sin(j*1.8)
        stroke("Crown strand",["lit","mid","deep","fur"][j%4],[(x-6,203-abs(j)*4,z-30,1),(x-10,181,z+8,6),(x-4,136,z+43,7),(x+11,69,z+51,5),(x+42,-22,z+46+9*sin(j),.4)],.68,6)
    return None
