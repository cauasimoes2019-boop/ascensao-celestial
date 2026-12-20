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
	await click("trail/atlas")
	await click("trail/mark4")
	assert(g.online.compass.route==4)
	g.hud.touch(2,Vector2(172,g.hud.h-230),true)
	for i in 155:
		await get_tree().create_timer(.1).timeout
		if g.online.zone==1:break
	g.hud.touch(2,Vector2.ZERO,false)
	await get_tree().create_timer(.35).timeout
	assert(g.online.zone==1 and g.online.field.size()==7)
	assert(g.online.province.mobs.size()==5 and g.online.compass.route==-1)
	await click("trail/atlas")
	await click("trail/mark3")
	assert(g.online.compass.route==3)
	await click("trail/atlas")
	await click("trail/mark-1")
	assert(g.online.compass.route==-1)
	print("TOUCH ATLAS, ROAD FROM PLAZA TO FOREST, LOCAL ACTORS AND NAVIGATION PASS")
	get_tree().quit()
