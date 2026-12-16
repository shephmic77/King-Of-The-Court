"""Additional guard and center meshes. Executed from build.py in bind space."""
cat=species=='leopard'
coat=mat('Coat','B6AA9D' if cat else '25242A')
ash=mat('Silver','E9D7BC' if cat else '5C5D63')
face_mat=mat('Face','EEDAB8' if cat else '706868')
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
    if cat:
        for v in ob.data.vertices:
            p=v.co
            if name.startswith(('Jersey','Torso','Armhole','Neck piping','Varsity','Crown patch','Side piping','Ribbed','Waistband')):
                # Narrow waist, V-shaped chest and higher rise on the shorts.
                taper=max(0,min(1,(p.z-.91)/.36))
                p.x*=.89+.18*taper
                p.y*=.93+.08*taper
            elif name.startswith(('Shorts','Gold hem','Ivory hem','Side seam')):
                p.z+=max(0,.81-p.z)*.16
                p.x*=.96
            elif name.startswith(('Finger','Palm','Opposable')):
                p.z=.56+(p.z-.56)*.82
                p.y=-.08+(p.y+.08)*1.1
            elif name.startswith('Leg '):
                s=1 if p.x>0 else -1
                p.x=s*.15+(p.x-s*.15)*(1.14 if p.z>.45 else 1.06)
            elif name.startswith('Sleeveless arm') and p.z>1.06:
                p.y*=1+.13*sin(pi*(p.z-1.06)/.34)
    if not cat:
        for v in ob.data.vertices:
            p=v.co
            if name.startswith(('Sleeveless arm','Wrist lock','Forearm tuft','Deltoid grain','Shoulder tuft','Sleeve fur')):
                mid=.64-.53*(p.z-.60)
                s=1 if p.x>0 else -1
                p.x=s*(mid+(abs(p.x)-mid)*1.54+.065*max(0,min(1,(p.z-.73)/.56)))
                p.y*=1.46
            elif name.startswith(('Palm','Finger','Opposable')):
                s=1 if p.x>0 else -1
                p.x=s*.66+(p.x-s*.66)*1.3
                p.y=-.08+(p.y+.08)*1.33
                p.z=.57+(p.z-.57)*1.08
            elif name.startswith(('Outsole','High top','Heel pull','Shoe flash','Sock','Lace')):
                s=1 if p.x>0 else -1
                p.x=s*.175+(p.x-s*.175)*1.21
            elif name.startswith('Leg '):
                p.x=(p.x-(.15 if p.x>0 else -.15))*1.33+(.15 if p.x>0 else -.15)
                p.y*=1.12
            elif p.z>.47:
                size=max(0,min(1,(p.z-.48)/.48))
                p.x*=1.15+.21*size
                p.y*=1.08+.22*size
def oval(name,m,x,y,z,a,b,c,w='Head'):
    loft(name,[(z+c*sin(t),x,-y,a*cos(t),b*cos(t)) for t in [-1.54,-1.22,-.89,-.51,0,.51,.89,1.22,1.54]],m,w,20)
def line(name,m,pts,r,d=1):
    tube(name,[(x*d,-y,z) for x,y,z in pts],r,m,'Head',10)
if cat:
    oval('Skull',coat,0,.103,1.682,.177,.189,.192)
    loft('Chin',[(1.453,0,-.29,.009,.018),(1.484,0,-.274,.074,.059),
          (1.524,0,-.25,.115,.101),(1.566,0,-.248,.131,.117),
          (1.6,0,-.223,.106,.093)],face_mat,'Head',16)
    oval('Bridge',ash,0,.266,1.689,.063,.067,.088)
    for d in (-1,1):
        oval('Ear',ink,.139*d,.056,1.809,.071,.054,.085)
        oval('Ear lining',ash,.14*d,.083,1.807,.052,.04,.064)
        for j in range(3):
            line('Ruff',face_mat if j else coat,[(.073,.193,1.699-j*.047),(.145,.171,1.669-j*.046),(.27-j*.016,.049,1.69-j*.081)],[.046,.078,.002],d)
        # Swept cheek blades with contrasting planes under the eyes.
        for j in range(2):
            line('Cheek blade',ash if j else face_mat,
                 [(.073,.258,1.666-.05*j),(.137,.235,1.655-.06*j),
                  (.183,.18,1.651-.084*j),(.252-.019*j,.103,1.617-.09*j)],
                 [.018,.05,.034,.001],d)
        line('Tear mark',ink,[(.036,.299,1.705),(.056,.299,1.678),(.119,.276,1.662)],
             [.009,.009,.001],d)
        line('Ear rim',coat,[(.08,.107,1.796),(.115,.107,1.874),(.189,.1,1.874),
                            (.208,.072,1.822),(.17,.084,1.773)],[.01,.017,.016,.011,.005],d)
        oval('Eye glint',white,.063*d,.322,1.72,.004,.002,.004)
        line('Upper lid',ink,[(.02,.304,1.706),(.047,.322,1.72),(.093,.312,1.734),
                              (.145,.238,1.744)],[.001,.006,.009,.002],d)
        oval('Whisker pads',face_mat,.06*d,.296,1.606,.093,.09,.069)
        line('Eye mask',ink,[(.018,.292,1.717),(.064,.282,1.708),(.112,.25,1.727),(.165,.174,1.74)],[.009,.037,.031,.002],d)
        oval('Iris',eye,.071*d,.307,1.713,.026,.011,.019)
        oval('Pupil',ink,.066*d,.316,1.714,.01,.006,.016)
        line('Brow',coat,[(.007,.313,1.725),(.049,.306,1.735),(.115,.272,1.762),(.173,.16,1.76)],[.006,.022,.028,.002],d)
        line('Mouth',ink,[(0,.379,1.594),(.043,.386,1.573),(.097,.375,1.584),(.132,.348,1.601)],[.003,.005,.004,.001],d)
        for j in range(3):
            line('Whisker',ash,[(.082,.383,1.602+j*.012),(.13,.358,1.605+j*.016),(.191,.304,1.591+j*.025)],[.002,.002,.0003],d)
        for x,y,z,r in [(.038,.241,1.799,.017),(.081,.213,1.801,.014),(.113,.22,1.675,.017),(.16,.215,1.651,.012),(.142,.207,1.69,.014),(.121,.177,1.782,.017)]:
            oval('Face spot',ink,d*x,y,z,r,.012,r*.92)
    loft('Nose',[(1.62,0,-.383,.007,.006),(1.648,0,-.386,.057,.026),(1.671,0,-.37,.054,.03),(1.68,0,-.34,.025,.012)],ink,'Head')
    # Dark right shooting sleeve.
    loft('Compression',[(z,-x,y,r,t) for z,x,y,r,t in [(.596,.638,-.062,.052,.067),(.72,.588,-.044,.081,.093),(.829,.54,-.02,.1,.111),(.94,.48,.012,.084,.087),(1.04,.421,-.008,.102,.113),(1.083,.396,-.014,.108,.113)]],black,lambda z:blend('Forearm_R','Arm_R',(z-.872)/.155),24)
    for j in range(13):
        x=.24+.074*j
        bone('Tail'+str(j),(0,x,.72),(0,x+.074,.72),'Pelvis' if not j else 'Tail'+str(j-1))
        tube('Tail section',[(0,x+t,.72) for t in [-.014,-.003,.077,.09]],[.05,.069,.07,.053],ink if j in (2,5,8,10,12) else coat,'Tail'+str(j),14)
else:
    oval('Traps',ash,0,-.018,1.394,.391,.215,.163,'Chest')
    for d in (-1,1):
        for j in range(9):
            u=j/8
            tube('Mantle',[(d*(.13+.15*u),.13,1.475),(d*(.179+.15*u),.154,1.413),(d*(.231+.135*u),.117,1.322-.022*sin(j))],[.021,.052,.001],ash if j%3 else coat,'Chest',8)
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
        # Low temples, wide masseter and silver chin fringe.
        oval('Masseter',ash,.123*d,.201,1.589,.083,.112,.119)
        line('Lower lid',face_mat,[(.04,.313,1.725),(.075,.322,1.712),
              (.122,.304,1.718),(.155,.265,1.742)],[.004,.012,.011,.003],d)
        line('Nasal fold',coat,[(.068,.383,1.675),(.107,.357,1.65),
              (.14,.342,1.613),(.153,.31,1.569)],[.001,.006,.005,.001],d)
        line('Lip',ash,[(0,.397,1.593),(.064,.39,1.594),(.125,.353,1.573)],
             [.008,.014,.002],d)
        oval('Eye glint',white,.074*d,.342,1.744,.004,.002,.004)
        for j in range(6):
            x=.012+j*.021
            line('Jaw fringe',ash if j%3 else coat,[(x,.32-.006*j,1.531),
                  (x,.305-.006*j,1.466+.006*j),(x+.009,.232,1.405+.01*j+.006*sin(j))],
                 [.019,.027,.002],d)
        for j in range(4):
            tube('Trap fringe',[(d*(.24+.026*j),.03,1.466-.01*j),
                 (d*(.33+.027*j),.042,1.432-.01*j),(d*(.411+.021*j),.07,1.358-.019*j)],
                 [.014,.042,.001],ash if j<2 else coat,'Chest',10)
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
