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
	assert(o.hero.has("guild"))
	await shot("bancaF")
	await click("ui/more")
	await click("hall/open")
	await shot("oficiosF")
	await click("hall/work")
	await get_tree().create_timer(.4).timeout
	assert(o.hero.guild.xp[0]==1 and o.hero.life.pills>=1)
	await click("hall/tab2")
	await shot("lojaF")
	await click("hall/buy")
	await get_tree().create_timer(.4).timeout
	assert(o.hero.life.herb==1)
	await click("hall/tab0")
	await shot("seitasF")
	await click("hall/trial")
	await get_tree().create_timer(.4).timeout
	assert(o.hero.guild.trial==0)
	await click("hall/tab3")
	await get_tree().create_timer(.5).timeout
	await click("hall/post")
	await click("hall/post")
	await get_tree().create_timer(.5).timeout
	assert(o.hero.has("listing"))
	await click("hall/revoke")
	await click("hall/revoke")
	await get_tree().create_timer(.5).timeout
	assert(not o.hero.has("listing") and o.hero.life.herb==1)
	await click("hall/tab4")
	await get_tree().create_timer(1.4).timeout
	await shot("leilaoF")
	o.send({"t":"life","op":"gather","i":0})
	await get_tree().create_timer(.4).timeout
	await click("hall/tab1")
	await click("hall/pick7")
	await click("hall/work")
	await get_tree().create_timer(.45).timeout
	assert(o.hero.guild.cargo.size()==4 and o.province.caravan[0].visible)
	await click("trail/close")
	await get_tree().create_timer(1.3).timeout
	await shot("caravanaF")
	await click("trail/map")
	await click("trail/go1")
	await get_tree().create_timer(.8).timeout
	assert(o.zone==1)
	await click("hall/open")
	await click("hall/tab0")
	await click("hall/route")
	assert(o.compass.route==11)
	print("TOUCH JOB, STALL, SCHOOL, MARKET, CANCEL, AUCTION AND HALL ROUTE PASS")
	get_tree().quit()
func shot(label):
	if DisplayServer.get_name()=="headless":return
	for j in 3:await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_jpg("res://previas/"+label+".jpg",.94)==OK)
