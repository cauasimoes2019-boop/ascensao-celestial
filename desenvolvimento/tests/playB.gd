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
	await click("trail/places")
	await click("trail/mark14")
	assert(o.compass.route==14)
	await click("trail/run")
	assert(o.running)
	await walk(5.5,12.5)
	await click("trail/explore")
	await get_tree().create_timer(.5).timeout
	assert(int(o.hero.journeys.known[0])&1024)
	await click("trail/atlas")
	await click("trail/places")
	await click("trail/links")
	await click("trail/warp0")
	await get_tree().create_timer(.5).timeout
	await walk(5.5,3.5)
	await walk(-17.5,3.5)
	await walk(-17.5,-12.5)
	await click("trail/explore")
	await get_tree().create_timer(.65).timeout
	assert(o.site==0 and o.province.guides.size()==2)
	for i in 3:
		var dest=preload("res://expedition.gd").goal(0,0,i)
		await walk(dest.x,dest.y)
		await click("trail/explore")
		await get_tree().create_timer(.4).timeout
	assert(int(o.hero.journeys.cleared[0])&1)
	await click("trail/return")
	await get_tree().create_timer(.65).timeout
	assert(o.site==-1 and o.compass.pos.distance_to(Vector2(-17.5,-12.5))<1.)
	print("TOUCH RUN, JOURNAL, ACTIVATION, WARP, VILLAGE, GUIDES, REWARD AND RETURN PASS")
	get_tree().quit()
func walk(x,y):
	var center=Vector2(172,g.hud.h-153)
	g.hud.touch(2,center,true)
	for i in 220:
		var delta=Vector2(x,y)-g.online.compass.pos
		if delta.length()<.58:break
		g.hud.drag(2,center+delta.normalized().rotated(g.online.turn)*72.)
		await get_tree().create_timer(.062).timeout
	g.hud.touch(2,center,false)
	await get_tree().create_timer(.24).timeout
	if g.online.compass.pos.distance_to(Vector2(x,y))>1.2:
		print("Stuck ",g.online.compass.pos," heading for ",x," ",y)
		get_tree().quit(3)
