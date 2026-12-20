extends Node3D
const MODEL=preload("res://art/cultivador.glb")
const Geo=preload("res://shapes.gd")
const SILK=preload("res://art/seda.gdshader")
const FABRIC=["167a78","942c44","4356aa","e7e3d4","683581","242536"]
const TRIM=["43ecd1","ff8857","98dfff","ffca75","f5a6ed","ffbf65"]
const HAIR=["1b1a31","603533","d4e2ef","343876","3aa797","a34055"]
const TONE=["ffcba4","d28b65","96533d","ffe1c5"]
var rig=MODEL.instantiate()
var anim
var skin=ShaderMaterial.new()
var trail
var aura
var crown
var weapon=0
var special
var style=""
const Forms=preload("res://forms.gd")
var current=""
var red=false
var in_lotus=false
var locks=[]
var faces=[]
var gear=[]
var eyes=ShaderMaterial.new()
var shell
var robes=[]
var style_index=0
var grade=0
var strike_clip=""
var resting=false
var realm=-1
var insignia
var seal_material=StandardMaterial3D.new()
var contact
const SPIRIT=["afebdf","63f7c6","58cefc","f8ca55","ba98ff","ff8654","ef89ce","d4fff2","a5afff","ff5d6d","fff0b9","fffce2"]
var mantle
var weave
func mantle_on(mesh,phase):
	var joint=BoneAttachment3D.new()
	shell.add_child(joint)
	joint.bone_name="Chest"
	mantle=MeshInstance3D.new()
	mantle.mesh=mesh
	weave=ShaderMaterial.new()
	weave.shader=preload("res://art/mantle.gdshader")
	weave.set_shader_parameter("phase",phase)
	weave.set_shader_parameter("cloth",skin.get_shader_parameter("fabric"))
	mantle.material_override=weave
	joint.add_child(mantle)
var scale_body=0
var prev_attack=0.
var last_hit=0.
var pulse=0.
var sparks=CPUParticles3D.new()

var accent=Color.WHITE
func make(host,rival):
	red=rival
	host.add_child(self)
	add_child(rig)
	anim=rig.get_node("AnimationPlayer")
	shell=rig.get_node("Jade/Skeleton3D")
	skin.shader=SILK
	eyes.shader=SILK
	for part in shell.get_children():
		part.material_override=skin
		if part.name.begins_with("Robe"):robes.append(part)
		if part.name.begins_with("Gear"): gear.append(part)
		if part.name.begins_with("Face"):
			faces.append(part)
			part.material_override=eyes
		if part.name.begins_with("Hair"): locks.append(part)
	crown=shell.get_node("Dragon")
	crown.hide()
	for clip in ["Breathe","Run","Walk","Lotus","Guard","Survey","Focus"]:
		anim.get_animation(clip).loop_mode=Animation.LOOP_LINEAR
	var g=Geo.new()
	for j in 3: g.post(Vector3.UP*(.036+j*.002),.001,.49-.094*j,.49-.094*j,["566772","425969","30495a"][j],32,.65)
	contact=g.build(self)
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g=Geo.new()
	g.ring(Vector3.UP*.047,.69,.012,"ffdc88")
	g.ring(Vector3.UP*.046,.73,.008,"ffda83")
	for j in 12:
		var v=Vector3.FORWARD.rotated(Vector3.UP,j*TAU/12)
		var b=v.cross(Vector3.UP)*.045
		var h=Vector3.UP*.047
		g.quad(h+v*.62,h+v*.72+b,h+v*.9,h+v*.72-b,"ffe395",false)
	aura=g.build(self)
	aura.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g=Geo.new()
	g.ring(Vector3.ZERO,.415,.011,"ffffff",40)
	g.ring(Vector3.ZERO,.511,.008,"ffffff",40)
	for j in 8:
		var v=Vector3.RIGHT.rotated(Vector3.UP,j*PI*.25)
		var side=v.cross(Vector3.UP)
		g.quad(v*.43,v*.49+side*.027,v*.58,v*.49-side*.027,"ffffff")
	insignia=g.build(self)
	insignia.rotation.x=PI*.5
	insignia.position=Vector3(0,1.54,-.53)
	insignia.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	seal_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	seal_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	insignia.material_override=seal_material
	insignia.hide()
	g=Geo.new()
	for i in 32:
		var f=float(i)/32
		var a=Vector3.BACK.rotated(Vector3.UP,-1.42+f*2.84)
		var b=a.rotated(Vector3.UP,.09)
		var r=.096*sin(PI*f)
		g.quad(a*(.99-r),a,b,b*(.99-r),"ff8451" if red else "56efd6",false)
		g.quad(a*.98,a,b,b*.98,"fff4c1",false)
	trail=g.build(self)
	trail.position.y=1.01
	customize(0,1 if red else 0,0,1 if red else 0,0,0)
	add_child(sparks)
	sparks.amount=22
	sparks.local_coords=true
	sparks.lifetime=1.65
	sparks.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	sparks.emission_sphere_radius=.56
	sparks.direction=Vector3.UP
	sparks.spread=11.
	sparks.gravity=Vector3(0,.4,0)
	sparks.initial_velocity_min=.53
	sparks.initial_velocity_max=1.02
	sparks.position.y=.4
	var spark=QuadMesh.new()
	spark.size=Vector2(.012,.046)
	var glint=StandardMaterial3D.new()
	glint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glint.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	glint.albedo_color=Color("ffeea0" if not red else "ff6057")
	spark.material=glint
	sparks.mesh=spark
	sparks.emitting=false
	equip(0)
	pose(0,0,0,0,0)
func customize(face,hair,dye,fabric,tone,build):
	style_index=posmod(fabric,6)
	fabric=style_index
	for part in robes:part.visible=part.name=="Robe"+str(style_index)
	if weave:weave.set_shader_parameter("cloth",Color(FABRIC[fabric]))
	for i in faces.size(): faces[i].visible=i==face
	for i in locks.size(): locks[i].visible=i==hair
	skin.set_shader_parameter("fabric",Color(FABRIC[fabric]))
	accent=Color(TRIM[fabric])
	skin.set_shader_parameter("trim",accent)
	skin.set_shader_parameter("tress",Color(HAIR[dye]))
	skin.set_shader_parameter("complexion",Color(TONE[tone]))
	eyes.set_shader_parameter("complexion",Color(TONE[tone]))
	scale_body=build
	rig.scale=[Vector3.ONE,Vector3(.86,1.01,.94),Vector3(1.13,1.02,1.06)][build]
func equip(k):
	if weapon!=k:Forms.arm(self,k)
	weapon=k
	for i in gear.size():gear[i].visible=i==k and not in_lotus
func clip(name,speed=1.,fade=.1,restart=false):
	if current!=name or restart:
		if restart and current==name: anim.stop(true)
		anim.play(name,fade,speed)
		current=name
	else: anim.speed_scale=1.
func pose(t,run,attack,dash,guard,damage=0.0,finish=0,heavy=false,combo=0):
	if in_lotus: stand()
	var start=attack>prev_attack+.01
	var hurt=damage>last_hit+.03
	last_hit=damage
	prev_attack=attack
	skin.set_shader_parameter("hit",maxf(0.,(damage-.19)*4.))
	eyes.set_shader_parameter("hit",maxf(0.,(damage-.19)*4.))
	if finish!=0: clip("Victory" if finish==1 else "Fall",1.,.11)
	elif dash>0:clip("Evade",1.34,.045)
	elif guard>0:clip("Guard",1.,.055)
	elif attack>.001 or start:
		if start or strike_clip=="":
			strike_clip="Comet" if heavy else "Pierce" if combo==3 else "Crescent" if combo in [2,5] else "Strike"+str(weapon)
		var move=Forms.motion(weapon,style)
		if move!="":
			if not anim.has_animation_library("Blade"):Forms.library(self)
			clip("Blade/"+move,1.27,.045,start)
		else:clip(strike_clip,1.65 if heavy else 1.52+weapon*.045,.045,start)
	elif hurt:clip("Flinch",1.6,.05,true)
	elif current=="Flinch" and anim.is_playing():pass
	elif run>.1:clip("Run" if run>.57 else "Walk",1.,.105)
	elif resting:clip("Focus" if style_index%2 else "Survey",1.,.2)
	else:clip("Breathe",1.,.16)
	trail.visible=attack>.03 and attack<.94
	trail.rotation.y=attack*2.1-1.05
	trail.rotation.z=[.22,.035,.08,.78,-.21,-.4,.04,1.39,.47,-.78,.14,-.29][weapon]
	sparks.emitting=guard>0 or heavy and attack>0 or grade>1 and run==0
	aura.visible=guard>0 or grade>=3
	aura.rotation.y=t*.47
	aura.scale=Vector3.ONE*(1.+grade*.025+.026*sin(t*2.))
func lotus(t):
	if not in_lotus:
		in_lotus=true
		equip(weapon)
	clip("Lotus",1.,0.)
	skin.set_shader_parameter("hit",0.)
	eyes.set_shader_parameter("hit",0.)
	trail.hide()
	sparks.emitting=true
	aura.visible=true
	aura.rotation.y=t*.35
func stand():
	in_lotus=false
	equip(weapon)
	if current=="Lotus":clip("Breathe",1.,0.)

# Build additional poses on the imported skeleton without changing its shared library.
func motion_library():
	var library=AnimationLibrary.new()
	var idle=anim.get_animation("Breathe")
	var poses={
		"Swim":{"Chest":.58,"ArmR":-1.17,"ArmL":-1.17,"KneeR":.43,"KneeL":.43},
		"Climb":{"Chest":.24,"ArmR":-1.84,"ArmL":-1.84,"KneeR":.89,"KneeL":.89,"ThighL":-.84,"ThighR":-.84},
		"Rise":{"Chest":.22,"ThighL":-.88,"ThighR":.24,"KneeL":1.05,"KneeR":.44,"ArmR":-.71,"ArmL":.6,"ElbowR":-.55},
		"Float":{"Chest":-.1,"ThighL":-.38,"ThighR":-.22,"KneeR":.76,"ArmR":-.9,"ArmL":-.78,"Tail":.68},
		"Land":{"Chest":.48,"ThighL":-.87,"ThighR":-.79,"KneeL":1.23,"KneeR":1.19,"ArmL":.46,"ArmR":.41},
		"Draw":{"Chest":-.22,"ArmR":-1.63,"ElbowR":-.77,"ArmL":-.72,"ThighR":-.36,"KneeR":.52}}
	for label in poses:
		var clip_data=Animation.new()
		clip_data.length=.25
		for i in idle.get_track_count():
			var path=idle.track_get_path(i)
			if idle.track_get_type(i)!=Animation.TYPE_ROTATION_3D:continue
			var bone=String(path.get_subname(0))
			var track=clip_data.add_track(Animation.TYPE_ROTATION_3D)
			clip_data.track_set_path(track,path)
			var neutral=idle.track_get_key_value(i,0)
			var rotated=neutral*Quaternion(Vector3.RIGHT,poses[label].get(bone,0.))
			if label in ["Swim","Climb"]:
				clip_data.length=1.16 if label=="Swim" else .86
				clip_data.loop_mode=Animation.LOOP_LINEAR
				var amplitude={"Arm":1.18,"Knee":.38,"Thigh":-.49,"Elbow":-.32}.get(bone.left(-1),0.)
				for j in 9:
					var phase=TAU*j/8.+(PI if bone.ends_with("L") else 0.)
					clip_data.rotation_track_insert_key(track,clip_data.length*j/8.,rotated*Quaternion(Vector3.RIGHT,amplitude*sin(phase)))
				continue
			clip_data.rotation_track_insert_key(track,0.,rotated)
			clip_data.rotation_track_insert_key(track,.25,neutral if label=="Land" else rotated)
		library.add_animation(label,clip_data)
	anim.add_animation_library("Field",library)
func field_pose(t,run,swing,dash,guard,hurt,heavy,air,up,land,charge,dead,freeze,combo,terrain_pose=""):
	if grade!=realm:
		realm=grade
		var hue=Color(SPIRIT[clampi(grade,0,11)])
		sparks.mesh.material.albedo_color=hue
		seal_material.albedo_color=hue
		skin.set_shader_parameter("spirit",hue)
		skin.set_shader_parameter("power",minf(1.,grade/8.))
		eyes.set_shader_parameter("spirit",hue)
		eyes.set_shader_parameter("power",minf(1.,grade/8.))
	insignia.visible=grade>=5 and not dead and dash<=0.
	insignia.rotation.y=t*.48
	insignia.scale=Vector3.ONE*(.63+.054*grade+.023*sin(2.6*t))
	if mantle:
		mantle.visible=not dead and dash<=0.
		weave.set_shader_parameter("speed",clampf(run,0.,1.))
		weave.set_shader_parameter("dusk",skin.get_shader_parameter("dusk"))
	if not anim.has_animation_library("Field"):motion_library()
	var extra=terrain_pose
	if air:extra="Field/Rise" if up else "Field/Float"
	elif land>0:extra="Field/Land"
	if charge:extra="Field/Draw"
	if extra!="" and not dead and dash<=0 and guard<=0 and swing<=0 and hurt<=0:
		clip(extra,1.,.065)
		trail.hide()
		sparks.emitting=charge
		aura.visible=charge
		skin.set_shader_parameter("hit",0.)
		eyes.set_shader_parameter("hit",0.)
		prev_attack=0.
	else:
		pose(t,run,swing,dash,guard,hurt,-1 if dead else 0,heavy,combo)
		if swing>0:
			trail.rotation.z+=[0.,-.37,.49,-.87,.18,1.03][clampi(int(combo),0,5)]
			trail.scale=Vector3.ONE*(1.65 if heavy else 1.22)
	anim.speed_scale=.04 if freeze>0 else 1.
