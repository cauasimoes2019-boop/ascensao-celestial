extends Node
func _ready():
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	g.hud.hide()
	g.hero.hide()
	g.terrace.hide()
	g.rival.hide()
	g.scape.wind.hide()
	g.scape.hero_shadow.hide()
	g.scape.foe_shadow.hide()
	g.camera.position=Vector3(0,2.1,6.45)
	g.camera.fov=43
	g.camera.look_at(Vector3(0,1.35,0))
	var geo=preload("res://shapes.gd").new()
	geo.tile(Vector3(0,-.1,0),20.,.096,14.,"253645")
	geo.tile(Vector3(0,0,-2),20,8,.1,"172735")
	var actors=[]
	for i in 3:
		var a=preload("res://warrior.gd").new()
		a.make(self,false)
		a.customize(i%2,i,i,2*i,i,0)
		a.position=Vector3((i-1)*2.29,0,0)
		a.rotation.y=-.47
		a.equip([0,1,3][i])
		a.anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		actors.append(a)
		geo.ring(a.position+Vector3.UP*.006,.77,.013,"cca966",44)
		geo.tile(Vector3(a.position.x*1.3,0,-1.92),2.85,6.,.02,"233e48" if i%2 else "293449")
	geo.build(self)
	DirAccess.make_dir_recursive_absolute("user://motion")
	print("FRAMES ",ProjectSettings.globalize_path("user://motion"))
	for frame in 54:
		for i in 3:
			var a=actors[i]
			var beat=frame%27
			var attack=["Crescent","Pierce","Comet"][(i+int(frame/27))%3]
			if beat==0:a.anim.play("Guard",.14)
			if beat==7:a.anim.play(attack,.12)
			if beat==21:a.anim.play("Breathe",.16)
			a.anim.advance(1./18.)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://motion/%03d.png"%frame)
	print("54 FRAMES PASS")
	get_tree().quit()
