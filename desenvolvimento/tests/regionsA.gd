extends Node
func _ready():
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	g.change("plaza")
	g.terrace.hide()
	g.hud.hide()
	g.hero.hide()
	g.online.local_id=1
	g.online.avatars[1]=g.hero
	g.online.field=[391,0]
	g.hero.position=Vector3.ZERO
	for i in 10:
		var p=preload("res://province.gd").new()
		g.online.province=p
		g.online.zone=i
		p.make(g,i)
		for m in p.mobs:m.hide()
		g.path.data.sun=2 if i in [0,5] else 1
		g.scape.tick(.1)
		g.camera.position=Vector3(2.7,3.3,5.9) if i in [0,1,3] else Vector3(5.4,5.4,7.9)
		if i in [1,4,6,7]:g.camera.position=Vector3(1.23,3.2,3.78)
		if i==8:g.camera.position=Vector3(19,3.87,-15)
		if i in [2,9]:g.camera.position=Vector3(1,2.35,5.65)
		g.camera.fov=61
		g.camera.look_at(Vector3(0,1.67,-6.7) if i!=8 else Vector3(19,1.7,-25))
		if i in [2,9]:g.camera.look_at(Vector3(-3.4,5.06,-9.))
		p.tick(g.online)
		g.scape.hero_shadow.hide()
		g.scape.foe_shadow.hide()
		for j in 3:await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://previas/regiao%d.jpg"%i,.92)
		print("ZONE ",i)
		p.free()
	get_tree().quit()
