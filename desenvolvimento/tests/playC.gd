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
	await click("trail/quick")
	assert(g.scene=="life" and o.hero.has("spirit"))
	await click("gate/cult_tab2")
	await press("attune_2")
	assert(o.hero.spirit.way==2)
	await click("gate/cult_tab0")
	for k in 3:
		if k:await get_tree().create_timer(3.05).timeout
		await press("meditate")
	assert(o.hero.spirit.practice[2]==3 and o.hero.spirit.streak==3)
	assert(o.hero.dao[0]==1)
	var coins=o.hero.coin
	await click("gate/cult_tab5")
	await press("claim_0")
	assert(o.hero.spirit.chapter==1 and o.hero.coin==coins+10)
	await click("gate/cult_tab1")
	await press("channel")
	await press("temper")
	assert(o.hero.spirit.nodes==1 and o.hero.spirit.vessel==1)
	await click("gate/cult_tab0")
	if o.hero.qi<o.hero.cap:await press("distill")
	if o.hero.qi<o.hero.cap:
		await get_tree().create_timer(3.1).timeout
		await press("meditate")
	assert(o.hero.qi>=o.hero.cap)
	await press("advance")
	assert(o.hero.level==1 and g.gate.sanctum.burst>0)
	await click("gate/cult_tab4")
	await press("rest")
	assert(o.hero.rest>0)
	await press("rest")
	assert(o.hero.rest==0)
	await click("social/enter")
	await get_tree().create_timer(.8).timeout
	assert(g.scene=="plaza" and not g.gate.sanctum.light.visible)
	print("TOUCH PRACTICE, DAO, CLAIM, MERIDIAN, DANTIAN, BREAKTHROUGH, RETREAT AND WORLD PASS")
	get_tree().quit()
func press(op):
	await click("gate/cult_"+op)
	await get_tree().create_timer(.48).timeout
