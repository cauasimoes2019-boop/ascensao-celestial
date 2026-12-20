extends Node
func _ready():
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	g.change("plaza")
	g.hud.hide()
	g.terrace.hide()
	g.scape.wind.hide()
	g.scape.hero_shadow.hide()
	g.scape.foe_shadow.hide()
	g.hero.anim.pause()
	g.hero.position=Vector3.ZERO
	g.camera.position=Vector3(3.2,4.1,4.8)
	g.camera.look_at(Vector3(0,.36,0))
	g.camera.fov=46
	var p=preload("res://province.gd").new()
	p.make(g,3)
	p.cart.hide()
	p.beacon.hide()
	for n in p.locals+p.mobs:n.hide()
	assert(p.sun.shadow_enabled)
	var images=[]
	for state in [false,true]:
		p.sun.shadow_enabled=state
		for i in 4:await RenderingServer.frame_post_draw
		var img=get_viewport().get_texture().get_image()
		images.append(img)
		img.save_jpg("res://previas/sombra%d.jpg"%int(state),.94)
	var changed=0
	for x in range(280,1000,3):
		for y in range(380,680,3):
			if images[0].get_pixel(x,y).get_luminance()-images[1].get_pixel(x,y).get_luminance()>.055:changed+=1
	print("DARKENED SAMPLES ",changed)
	assert(changed>80)
	print("SHADOW PASS")
	get_tree().quit()
