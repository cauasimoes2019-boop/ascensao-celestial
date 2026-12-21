extends Node
const L=preload("res://living.gd")
const R=preload("res://rhythm.gd")
func _ready():
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	g.change("plaza")
	g.terrace.hide()
	g.hud.hide()
	g.hero.hide()
	var o=g.online
	o.local_id=1
	o.hero={"atlas":{"flags":0}}
	o.avatars[1]=g.hero
	o.zone=1
	var p=preload("res://province.gd").new()
	p.make(g,1)
	for epoch in 11:
		var k=L.kind(1,epoch)
		o.field=[epoch*240,0]
		o.pulse=[[epoch,0,0,0],1,0,1,""]
		o.compass.news.sync(o)
		g.time=epoch+1.4
		var pt=R.world(L.spot(1,epoch))
		pt.y=p.height_at(pt)
		g.hero.position=pt
		g.camera.position=pt+Vector3(3.2,3.5,6.1)
		g.camera.fov=48
		g.camera.look_at(pt+Vector3.UP*1.32)
		p.tick(o)
		assert(p.omen.visible and p.last_event==k)
		if DisplayServer.get_name()!="headless" and k in [1,3,7,9]:
			for j in 4:await RenderingServer.frame_post_draw
			assert(get_viewport().get_texture().get_image().save_jpg("res://previas/sinal%dE.jpg"%k,.94)==OK)
	print("11 EVENT LANDMARKS PASS")
	get_tree().quit()
