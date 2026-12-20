extends Node
var g
func shot(name_id,eye,focus):
	g.camera.position=eye
	g.camera.fov=54
	g.camera.look_at(focus)
	g.scape.avoid(g.online.province,focus,eye)
	if name_id=="chuva":g.online.province.grove.drops.position=eye+Vector3(0,4,-4)
	for i in 3:await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	assert(img.save_jpg("res://previas/"+name_id+".jpg",.91)==OK)
	print("CAPTURE ",name_id)
func _ready():
	g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	g.change("plaza")
	g.terrace.hide()
	g.hud.hide()
	g.online.zone=1
	g.online.province=preload("res://province.gd").new()
	var p=g.online.province
	p.make(g,1)
	g.online.compass.landmarks(g)
	g.hero.position=Vector3(0,0,1.4)
	g.hero.scale=Vector3.ONE*.62
	g.hero.rotation.y=PI
	g.hero.mantle_on(p.grove.pieces["Mantle"],0.)
	g.hero.field_pose(1.,0.,0.,0.,0.,0.,false,false,false,0.,false,false,0.,0)
	g.online.local_id=1
	g.online.avatars[1]=g.hero
	g.online.field=[180,0]
	for mob in p.mobs:mob.hide()
	g.scape.tick(.1)
	p.tick(g.online)
	await shot("bosque",Vector3(0,3.45,5.85),Vector3(0,.64,1.4))
	await shot("manto",Vector3(1.12,1.26,3.15),Vector3(0,.75,1.4))
	g.hero.hide()
	g.online.province.grove.ground.set_shader_parameter("traveler",Vector2(50,50))
	g.scape.hero_shadow.hide()
	await shot("ponte",Vector3(4.1,2.7,4.1),Vector3(11,1.,-3.4))
	await shot("vila",Vector3(-17.9,2.5,-6),Vector3(-17.9,1.2,-14.))
	await shot("vale",Vector3(-7,11,11),Vector3(5,1,-10))
	g.path.data.sun=2
	g.online.field[0]=398
	g.scape.tick(.2)
	p.tick(g.online)
	g.scape.hero_shadow.hide()
	await shot("chuva",Vector3(-17.9,2.6,-5.1),Vector3(-17.9,1.55,-14.))
	get_tree().quit()
