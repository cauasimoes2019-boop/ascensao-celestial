extends Node
const X=preload("res://expedition.gd")
func _ready():
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	g.change("plaza")
	g.terrace.hide()
	g.hud.hide()
	g.hero.hide()
	g.online.local_id=1
	g.online.hero={"atlas":{"flags":0}}
	X.init(g.online.hero)
	g.online.avatars[1]=g.hero
	g.online.field=[200,0]
	g.hero.position=Vector3.ZERO
	for pose in ["Field/Swim","Field/Climb"]:
		g.hero.field_pose(1.,1.,0.,0.,0.,0.,false,false,false,0.,false,false,0.,0,pose)
		assert(g.hero.current==pose)
		g.hero.anim.advance(.24)
		var arm=g.hero.shell.find_bone("ArmR")
		var rot=g.hero.shell.get_bone_pose_rotation(arm)
		g.hero.anim.advance(.42)
		assert(not rot.is_equal_approx(g.hero.shell.get_bone_pose_rotation(arm)))
	var count=0
	for z in 10:
		for i in 10:
			var kind=X.kind(z,i)
			if kind in ["Veio de Qi","Formação","Segredo","Cume"]:continue
			var p=preload("res://interior.gd").new()
			g.online.province=p
			g.online.site=i
			g.online.zone=z
			p.make(g,z,i)
			assert(p.walls.size()>=X.obstacles(z,i).size() and p.seals.size()==3)
			g.camera.position=Vector3(.8,5.5,9.4)
			g.camera.fov=64
			g.camera.look_at(Vector3(0,.5,-2.))
			for j in 3:
				g.online.stage=j
				p.tick(g.online)
				assert(p.seals[j].visible and p.seals.filter(func(s):return s.visible).size()==3-j)
			if DisplayServer.get_name()!="headless" and ((z==1 and i in [3,5,7]) or (z==3 and i==8) or (z==9 and i==6)):
				g.online.stage=0
				p.tick(g.online)
				if kind=="Chefe" or kind=="Masmorra":
					var spirit=preload("res://spirits.gd").new()
					spirit.make(p,10 if kind=="Chefe" else (z+i)%12,2,true)
					spirit.scale=Vector3.ONE*(1.78 if kind=="Chefe" else 1.38)
					spirit.animate(1.)
				for n in 3:await RenderingServer.frame_post_draw
				assert(get_viewport().get_texture().get_image().save_jpg("res://previas/destino%d-%d.jpg"%[z,i],.93)==OK)
			p.free()
			count+=1
			await get_tree().process_frame
	assert(count==88)
	print("88 INTERIORS, 264 OBJECTIVE STATES PASS")
	get_tree().quit()
