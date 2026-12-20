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
	g.camera.position=Vector3(0,2.19,6.16)
	g.camera.fov=38
	g.camera.look_at(Vector3(0,1.1,0))
	var geo=preload("res://shapes.gd").new()
	geo.tile(Vector3(0,-.09,0),16.,.086,12.,"253645")
	geo.tile(Vector3(0,0,-2),20,8,.1,"172735")
	for i in 6:
		var a=preload("res://warrior.gd").new()
		a.make(self,false)
		a.customize(i%2,i%3,[0,1,2,0,3,2][i],i,[0,2,1,3,1,0][i],i%3)
		a.position=Vector3((i-2.5)*1.205,0,0)
		a.rotation.y=(2.5-i)*.09
		a.equip(2)
		assert(a.robes.size()==6 and a.robes.filter(func(n):return n.visible).size()==1)
		for clip in ["Focus","Survey","Crescent","Pierce","Comet"]:assert(a.anim.has_animation(clip))
		geo.ring(a.position+Vector3.UP*.006,.406,.009,"cca966",44)
		geo.tile(Vector3(a.position.x,0,-1.92),1.52,7.,.02,"233e48" if i%2 else "293449")
	geo.build(self)
	for i in 4:await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://previas/trajes.jpg",.95)
	g.camera.position=Vector3(-.58,1.8,.99)
	g.camera.look_at(Vector3(-.6025,1.787,0))
	for i in 3:await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://previas/rosto.jpg",.95)
	print("WARDROBE PASS")
	get_tree().quit()
