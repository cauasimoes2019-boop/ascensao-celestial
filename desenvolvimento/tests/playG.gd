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
	assert(o.hero.has("circle"))
	await click("ui/more")
	await click("socialg/open")
	await get_tree().create_timer(.3).timeout
	await click("socialg/tab3")
	await shot("rankingG")
	await click("socialg/tab4")
	await shot("terrasG")
	await click("socialg/tab0")
	if OS.get_environment("JADE_VISITORS")=="yes":
		assert(o.people.size()==4)
		await click("socialg/who1")
		await get_tree().create_timer(.4).timeout
		assert(o.company.info[0]=="Orvalho")
		await shot("redeG")
		await click("socialg/group")
		for j in 60:
			if o.company.state.group.size()==2:break
			await get_tree().create_timer(.1).timeout
		assert(o.company.state.group.size()==2)
		await click("socialg/tab2")
		await shot("grupoG")
	await click("trail/close")
	await shot("pracaG")
	var uid=o.hero.circle.uid
	var last=o.local_id
	o.ws.close(1000)
	await get_tree().create_timer(3.3).timeout
	assert(g.scene=="plaza" and o.hero.circle.uid==uid and o.local_id!=last)
	print("SOCIAL TABS, AUTHENTICATED AUTOMATIC RECONNECT PASS")
	get_tree().quit()
func shot(label):
	if DisplayServer.get_name()=="headless":return
	for j in 3:await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_jpg("res://previas/"+label+".jpg",.94)==OK)
