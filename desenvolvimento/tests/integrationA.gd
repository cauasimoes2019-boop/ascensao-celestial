extends Node
func _ready():
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	g.change("plaza")
	g.terrace.hide()
	g.online.hero={"friends":[],"sales":[]}
	g.online.local_id=1
	g.online.avatars[1]=g.hero
	var actor=g.hero
	var count=0
	for style in 6:
		for hair in 3:
			for face in 2:
				for body in 3:
					for tone in 4:
						for dye in 6:
							actor.customize(face,hair,dye,style,tone,body)
							assert(actor.faces[face].visible and actor.locks[hair].visible and actor.shell.get_node("Robe"+str(style)).visible)
							count+=1
	for i in 6:
		actor.equip(i)
		for k in range(1,7):
			actor.grade=k
			actor.field_pose(1.,0.,0.,0.,0.,0.,false,false,false,0.,false,false,0.,k)
			actor.field_pose(1.,0.,.31,0.,0.,0.,k==6,false,false,0.,false,false,0.,k)
			var want="Comet" if k==6 else "Crescent" if k in [2,5] else "Pierce" if k==3 else "Strike"+str(i)
			assert(actor.current==want and actor.insignia.visible==(k>=5))
			actor.anim.advance(.13)
			assert(actor.shell.get_bone_global_pose(actor.shell.find_bone("Chest")).is_finite())
	for quality in 4:
		g.path.data.quality=quality
		g.path.data.low=quality==0
		g.apply_settings()
		for z in 10:
			g.online.zone=z
			var p=preload("res://province.gd").new()
			g.online.province=p
			p.make(g,z)
			assert(p.sun.shadow_enabled==(quality>0) and p.mantle_mesh!=null)
			for moment in [15,398,470]:
				g.online.field=[moment,0]
				g.scape.tick(.1)
				p.tick(g.online)
				assert(p.height_at(Vector3.ZERO)==0.)
				if z==1:assert(p.grove.drops.emitting==(moment==398))
				if z==8:assert(p.climate.sails.size()==10)
				if z==9:assert(p.climate.floating.size()==17)
			p.free()
			await get_tree().process_frame
	print(count," APPEARANCES, 36 COMBAT CLIPS, 40 QUALITY-REGION PAIRS, WEATHER PASS")
	get_tree().quit()
