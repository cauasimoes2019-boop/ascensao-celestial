extends RefCounted
const Geo=preload("res://shapes.gd")
const GOLD="ffc667"
const JADE="64ffea"
const STEEL="d8edfc"
static func blade(g,a,b,w):
	var d=(b-a).normalized()
	var v=d.cross(Vector3.BACK)*w
	var mid=a.lerp(b,.76)
	g.beam(a-d*.16,a,.035,.031,"4c313a")
	g.beam(a-v*1.44,a+v*1.44,.03,.03,GOLD)
	for signum in [-1,1]:
		var h=STEEL if signum==1 else "72b3d6"
		g.quad(a,a+v*signum,mid+v*signum*.62,mid,h)
		g.tri(mid,mid+v*signum*.62,b,h)
	g.beam(a,b,.012,.001,JADE)
static func arm(actor,w):
	if is_instance_valid(actor.special):
		actor.special.hide()
		actor.special.queue_free()
	actor.special=null
	if w<6:return
	var joint=BoneAttachment3D.new()
	actor.shell.add_child(joint)
	joint.bone_name="PalmR"
	actor.special=joint
	var g=Geo.new()
	match w:
		6:
			for d in [-1,1]:
				var prev=Vector3.ZERO
				for j in range(1,11):
					var f=j*.1
					var p=Vector3(.29*f*f,.82*d*f,0)
					g.beam(prev,p,.043-.023*f,.04-.024*f,GOLD if j%4==0 else "89492d")
					prev=p
				g.beam(prev,Vector3(.29,0,0),.005,.005,JADE,4)
			g.beam(Vector3(.32,0,0),Vector3(-.59,0,0),.015,.015,STEEL)
			g.beam(Vector3(-.59,0,0),Vector3(-.75,0,0),.051,.001,JADE)
		7:blade(g,Vector3.UP*.13,Vector3.UP*1.82,.18)
		8:
			var prev=Vector3.ZERO
			for i in 13:
				var v=Vector3.UP.rotated(Vector3.BACK,(i-6)*.21)
				if i:g.tri(Vector3.ZERO,prev*.76,v*.76,"207887" if i%2 else "32a4ae")
				g.beam(Vector3.ZERO,v*.83,.014,.009,GOLD)
				g.beam(v*.76,v*.91,.032,.001,STEEL)
				prev=v
		9:
			for i in 12:
				var center=Vector3(.17*sin(i*.23),-i*.104,0)
				var dir=Vector3.RIGHT if i%2 else Vector3.BACK
				for k in 8:
					var t=k*PI/4.
					g.beam(center+dir*.042*sin(t)+Vector3.UP*.074*cos(t),center+dir*.042*sin(t+.785)+Vector3.UP*.074*cos(t+.785),.012,.012,GOLD if i%3==0 else STEEL,4)
			g.rock(Vector3(0,-1.32,0),Vector3(.11,.19,.11),JADE)
		10:
			joint.bone_name="Chest"
			g.tile(Vector3.DOWN*.58,.31,1.16,.08,"5e2b37")
			for j in 7:
				var p=Vector3((j-3)*.037,-.55,.054)
				g.beam(p,p+Vector3.UP*1.1,.005,.005,JADE if j%2 else GOLD,4)
			for y in [-.58,.5]:g.tile(Vector3(0,y,0),.37,.06,.15,GOLD)
		11:
			joint.bone_name="Chest"
			for j in range(-2,3):
				var v=Vector3.UP.rotated(Vector3.BACK,j*.56)
				var p=v*.49+Vector3(0,.2,-.36)
				blade(g,p,p+v*.79,.065)
	var model=g.build(joint)
	if w==10:
		model.position=Vector3(0,.08,.47)
		model.rotation_degrees=Vector3(-64,0,90)
	if w==6:model.rotation.y=PI*.5
# Animate relative to the imported rest pose. Keys span anticipation, contact and recovery.
static func library(actor):
	var lib=AnimationLibrary.new()
	var idle=actor.anim.get_animation("Breathe")
	var moves={
		"Bow":[-.51,-1.14,.96,-1.5,-.52],
		"Split":[.53,-2.52,-.26,-2.14,-.37],
		"Fan":[-1.22,-1.04,.32,.54,-.3],
		"Whip":[1.19,-1.87,-.55,.72,.55],
		"Song":[-.18,-.65,-.61,-.73,.15],
		"Orbit":[.86,-2.31,-.5,-2.55,-.37],
		"RiseCut":[-.61,.84,-.87,-.95,-2.16],
		"Wheel":[1.38,-1.21,-.28,.54,.11],
		"Sky":[.67,-2.44,-.52,-1.68,1.04],
		"Seal":[.22,-1.26,-1.24,-1.24,-.38],
		"End":[-1.14,-2.12,-.22,-1.37,1.22]}
	for key in moves:
		var v=moves[key]
		var anim=Animation.new()
		anim.length=.49
		for j in idle.get_track_count():
			if idle.track_get_type(j)!=Animation.TYPE_ROTATION_3D:continue
			var path=idle.track_get_path(j)
			var bone=String(path.get_subname(0))
			var rest=idle.track_get_key_value(j,0)
			var track=anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(track,path)
			for k in 6:
				var load_pose=[0.,1.,.18,0.,0.,0.][k]
				var drive=[0.,0.,.85,1.,.56,0.][k]
				var torsion=v[0]*(load_pose-drive)
				var rot=Vector3.ZERO
				match bone:
					"Chest":rot=Vector3(-.14*load_pose+.34*drive,torsion,.16*torsion)
					"Head":rot.y=-torsion*.46
					"ArmR":rot=Vector3(v[1]*load_pose+(v[4]-1.)*drive,torsion*.44,.44*load_pose)
					"ArmL":rot=Vector3(v[3]*load_pose+(-.83 if key=="Song" else -1.4 if key in ["Bow","Seal"] else .47)*drive,-torsion*.36,-.4*load_pose)
					"PalmR":
						if key=="Bow":rot.x=1.42*drive+.35*load_pose
						if key=="Split":rot.x=1.47*drive+1.58*load_pose
						if key=="Fan":rot.x=1.22*drive+.4*load_pose
					"ElbowR":rot.x=v[2]*load_pose-.24*drive
					"ElbowL":rot.x=-.58*load_pose-.26*drive
					"ThighL":rot.x=-.5*load_pose-.38*drive
					"KneeL":rot.x=.65*load_pose+.43*drive
					"ThighR":rot.x=.51*drive
					"KneeR":rot.x=.48*load_pose
					"Tail":rot.x=.6*drive
				anim.rotation_track_insert_key(track,[0.,.11,.19,.23,.34,.49][k],rest*Quaternion.from_euler(rot))
		lib.add_animation(key,anim)
	actor.anim.add_animation_library("Blade",lib)
static func motion(w,style):
	if style=="execute":return "End"
	if style=="aerial":return "Sky"
	if style=="rise":return "RiseCut"
	if style=="sweep":return "Wheel"
	if style in ["art","clash"]:return "Seal"
	return ["Bow","Split","Fan","Whip","Song","Orbit"][w-6] if w>=6 else ""
