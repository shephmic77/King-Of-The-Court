"""Additional guard and center meshes. Executed from build.py in bind space."""
cat=species=='leopard'
coat=mat('Coat','9F958B' if cat else '25242A')
ash=mat('Silver','E9D7BC' if cat else '49474D')
face_mat=mat('Face','D5C5A9' if cat else '585254')
ink=mat('Mark','2A2626' if cat else '161519')
eye=mat('Amber','F39F28' if cat else 'A96835')
white=mat('Band','EFE4D2')
# Shape the uniform and torso with the shoulder girdle, keeping hands on the rig.
for ob in before:
    if ob.type!='MESH':continue
    name=ob.name
    if name.startswith(('Wrist lock','Deltoid grain','Calf grain','Sleeve fur','Shoulder tuft','Forearm tuft')) and cat:
        bpy.data.objects.remove(ob,do_unlink=True)
        continue
    if ob.data.materials[0] in (fur,palm,skin,sable,dark):
        ob.data.materials[0]=coat if ob.data.materials[0]==fur else (face_mat if ob.data.materials[0] in (palm,skin) else ash)
    if not cat:
        for v in ob.data.vertices:
            p=v.co
            if name.startswith(('Sleeveless arm','Wrist lock','Forearm tuft','Deltoid grain','Shoulder tuft','Sleeve fur')):
                mid=.64-.53*(p.z-.60)
                s=1 if p.x>0 else -1
                p.x=s*(mid+(abs(p.x)-mid)*1.39+.055*max(0,min(1,(p.z-.73)/.56)))
                p.y*=1.37
            elif name.startswith(('Palm','Finger','Opposable')):
                p.y*=1.12
            elif name.startswith('Leg '):
                p.x=(p.x-(.15 if p.x>0 else -.15))*1.18+(.15 if p.x>0 else -.15)
                p.y*=1.12
            elif p.z>.47:
                size=max(0,min(1,(p.z-.48)/.48))
                p.x*=1+.26*size
                p.y*=1+.23*size
def oval(name,m,x,y,z,a,b,c,w='Head'):
    loft(name,[(z+c*sin(t),x,-y,a*cos(t),b*cos(t)) for t in [-1.54,-1.22,-.89,-.51,0,.51,.89,1.22,1.54]],m,w,20)
def line(name,m,pts,r,d=1):
    tube(name,[(x*d,-y,z) for x,y,z in pts],r,m,'Head',10)
if cat:
    oval('Skull',coat,0,.103,1.674,.184,.176,.193)
    oval('Chin',face_mat,0,.248,1.547,.114,.105,.074)
    oval('Bridge',ash,0,.266,1.689,.063,.067,.088)
    for d in (-1,1):
        oval('Ear',ink,.139*d,.056,1.809,.071,.054,.085)
        oval('Ear lining',ash,.14*d,.083,1.807,.052,.04,.064)
        for j in range(3):
            line('Ruff',face_mat if j else coat,[(.073,.193,1.699-j*.047),(.145,.171,1.669-j*.046),(.252-j*.016,.076,1.68-j*.069)],[.046,.078,.002],d)
        oval('Whisker pads',face_mat,.061*d,.281,1.613,.094,.087,.077)
        line('Eye mask',ink,[(.018,.292,1.717),(.064,.282,1.708),(.112,.25,1.727),(.165,.174,1.74)],[.009,.037,.031,.002],d)
        oval('Iris',eye,.071*d,.307,1.713,.026,.011,.019)
        oval('Pupil',ink,.066*d,.316,1.714,.01,.006,.016)
        line('Brow',coat,[(.007,.313,1.725),(.049,.306,1.735),(.115,.272,1.762),(.173,.16,1.76)],[.006,.022,.028,.002],d)
        line('Mouth',ink,[(0,.362,1.594),(.043,.364,1.573),(.097,.349,1.584),(.132,.31,1.601)],[.003,.005,.004,.001],d)
        for j in range(3):
            line('Whisker',ash,[(.082,.365,1.602+j*.012),(.13,.34,1.605+j*.016),(.191,.304,1.591+j*.025)],[.002,.002,.0003],d)
        for x,y,z,r in [(.038,.241,1.799,.017),(.081,.213,1.801,.014),(.113,.22,1.675,.017),(.16,.215,1.651,.012),(.142,.207,1.69,.014),(.121,.177,1.782,.017)]:
            oval('Face spot',ink,d*x,y,z,r,.012,r*.92)
    loft('Nose',[(1.62,0,-.366,.007,.006),(1.648,0,-.369,.057,.026),(1.671,0,-.351,.054,.03),(1.68,0,-.34,.025,.012)],ink,'Head')
    # Dark right shooting sleeve.
    loft('Compression',[(z,-x,y,r,t) for z,x,y,r,t in [(.596,.638,-.062,.052,.067),(.72,.588,-.044,.081,.093),(.829,.54,-.02,.1,.111),(.94,.48,.012,.084,.087),(1.04,.421,-.008,.102,.113),(1.083,.396,-.014,.108,.113)]],black,lambda z:blend('Forearm_R','Arm_R',(z-.872)/.155),24)
    for j in range(13):
        x=.24+.074*j
        bone('Tail'+str(j),(0,x,.72),(0,x+.074,.72),'Pelvis' if not j else 'Tail'+str(j-1))
        tube('Tail section',[(0,x+t,.72) for t in [-.014,-.003,.077,.09]],[.05,.069,.07,.053],ink if j in (2,5,8,10,12) else coat,'Tail'+str(j),14)
else:
    oval('Traps',ash,0,-.018,1.395,.343,.196,.16,'Chest')
    oval('Skull',coat,0,.085,1.692,.246,.205,.263)
    oval('Jaw',ash,0,.232,1.584,.181,.154,.162)
    oval('Muzzle',face_mat,0,.283,1.61,.159,.121,.118)
    oval('Nose',ash,0,.334,1.69,.102,.074,.067)
    loft('Headband',[(z,0,-.088,w,t) for z,w,t in [(1.819,.219,.202),(1.826,.232,.21),(1.887,.213,.19),(1.897,.191,.166)]],white,'Head',36)
    for j in range(-6,7):
        x=j*.024
        h=1.947-.003*j*j
        line('Crest',coat if j%3 else ash,[(x,.19,h-.072),(x,.098,h+.016),(x-.018,-.02,h+.093+.009*sin(j*3))],[.027,.049,.001])
    for d in (-1,1):
        oval('Ear',ash,d*.224,.089,1.701,.046,.039,.061)
        oval('Ear well',ink,d*.241,.119,1.703,.024,.014,.037)
        oval('Eye socket',ink,d*.084,.262,1.741,.077,.063,.048)
        oval('Iris',eye,d*.079,.326,1.739,.024,.014,.017)
        oval('Pupil',ink,d*.079,.338,1.739,.009,.005,.011)
        oval('Nostril',ink,d*.039,.399,1.69,.026,.014,.014)
        line('Brow',ash,[(0,.313,1.766),(.048,.318,1.774),(.125,.291,1.804),(.204,.188,1.751)],[.031,.034,.045,.028],d)
        line('Scowl',ink,[(0,.405,1.61),(.081,.392,1.607),(.13,.353,1.582)],[.005,.006,.003],d)
        for j in range(7):
            x=.15+.011*j
            line('Beard',coat if j%3 else ash,[(x,.189-.01*j,1.738),(x+.037,.204-.01*j,1.62),(x+.016,.173-.01*j,1.478+.009*j)],[.03,.061,.002],d)
        loft('Elbow band',[(z,d*x,y,r,t) for z,x,y,r,t in [(.881,.539,0,.125,.132),(.89,.535,0,.126,.137),(.95,.501,.009,.114,.12),(.97,.491,.009,.115,.124)]],white,lambda z:blend('Forearm_'+('L' if d>0 else 'R'),'Arm_'+('L' if d>0 else 'R'),(z-.872)/.155),24)
