extends Node
var g
func click(id,release=true):
	await get_tree().create_timer(.12).timeout
	RenderingServer.force_draw()
	for z in g.hud.zones:
		if z[1]!=id:continue
		var pos=z[0].get_center()
		g.hud.touch(4,pos,true)
		if release:g.hud.touch(4,pos,false)
		return
	push_error("MISSING "+id+" "+str(g.hud.zones))
	get_tree().quit(2)
func _ready():
	g=load("res://arena.tscn").instantiate()
	add_child(g)
	await get_tree().create_timer(.25).timeout
	print("HUD ",g.hud.zones.size())
	assert(g.scene=="title")
	for z in g.hud.zones:assert(z[1]!="gate/legacy")
	g.gate.destination="plaza"
	g.change("online")
	g.online.connect_server("ws://127.0.0.1:"+OS.get_environment("TEST_PORT"))
	await get_tree().create_timer(1.2).timeout
	assert(g.scene=="plaza")
	assert(g.online.field.size()==2 and g.online.province.locals.size()==5)
	var o=g.online
	assert(o.hero.has("living") and o.province.cast.size()==9)
	await shot("ruasE")
	await click("ui/more")
	await click("pulse/open")
	await shot("mundoE")
	await click("pulse/pick0")
	await shot("lianE")
	await click("pulse/0")
	await get_tree().create_timer(.65).timeout
	assert(o.hero.living.rep==1)
	await click("pulse/open")
	await click("pulse/pick-1")
	await click("pulse/route")
	assert(o.compass.news.follow==-1)
	await click("trail/map")
	await click("trail/go1")
	await get_tree().create_timer(.95).timeout
	assert(o.zone==1 and o.pulse.size()==5 and o.pulse[1]==1)
	await shot("florestaE")
	print("TOWN, ROUTE, REPUTATION, REGION PASS")
	get_tree().quit()
func shot(label):
	if DisplayServer.get_name()=="headless":return
	for j in 3:await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_jpg("res://previas/"+label+".jpg",.94)==OK)
