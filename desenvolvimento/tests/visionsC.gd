extends Node
var g
func preview(name):
	for j in 4:
		await get_tree().process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	RenderingServer.force_draw()
	for z in g.hud.zones:
		assert(z[0].position.x>=0 and z[0].position.y>=0 and z[0].end.x<=g.hud.w and z[0].end.y<=g.hud.h)
	if DisplayServer.get_name()!="headless" and name!="":
		assert(get_viewport().get_texture().get_image().save_jpg("res://previas/"+name+".jpg",.93)==OK)
func _ready():
	g=load("res://arena.tscn").instantiate()
	add_child(g)
	await get_tree().process_frame
	var p={"root":5,"elements":[2,1],"level":17,"qi":248,"coin":84,"sect":0,"weapon":0,"rest":0,"karma":0,"ore":2,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0],"atlas":{"flags":15},"trail":{"zone":2}}
	preload("res://expedition.gd").init(p)
	preload("res://pilgrim.gd").new().run(p)
	preload("res://spirit.gd").init(p)
	p.spirit.echo=11
	p.spirit.nodes=5
	p.spirit.clarity=89
	p.spirit.wisdom=32
	p.life.soul.stats.fill(4)
	p.life.paths.fill(2)
	p.life.soul.body=6
	p.talent=3
	p.qi=163
	g.change("life")
	var a=JSON.parse_string(JSON.stringify(p))
	g.online.hero=a
	for i in 6:
		g.gate.sanctum.tab=i
		await preview(["cultivo","meridianos","","raiz","","cronica"][i])
	g.gate.sanctum.tab=0
	a.qi=a.cap
	a.mark=2
	a.ritual=1
	await preview("tribulacao")
	a.spirit.shadow=1
	await preview("sombra")
	a.spirit.shadow=-1
	a.level=18
	a.spirit.core=4
	a.qi=0
	a.cap=204
	g.gate.sanctum.ignite(g,a)
	await preview("ascensao")
	assert(g.gate.sanctum.light.visible)
	g.change("title")
	await get_tree().process_frame
	await get_tree().process_frame
	assert(not g.gate.sanctum.light.visible)
	print("6 CULTIVATION TABS, TRIAL, DEMON, LIGHT AND TRANSITION PASS")
	get_tree().quit()
