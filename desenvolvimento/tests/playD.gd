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
	assert(o.hero.has("martial"))
	await click("blade/open")
	await shot("armasD")
	for w in range(6,12):
		await click("blade/weapon_"+str(w))
		await click("blade/equip")
		await get_tree().create_timer(.39).timeout
		var actor=o.avatars[o.local_id]
		assert(actor.weapon==w and is_instance_valid(actor.special))
		assert(o.hero.weapon==0)
	if DisplayServer.get_name()!="headless":await get_tree().create_timer(1.3).timeout
	await click("blade/page_1")
	await click("blade/tech_4")
	await shot("tecnicasD")
	await click("blade/bind_3")
	await get_tree().create_timer(.38).timeout
	assert(o.hero.martial.slots[3]==4)
	await click("trail/close")
	await click("trail/map")
	await click("trail/go1")
	await get_tree().create_timer(.73).timeout
	assert(o.encounter.size()==21)
	await click("blade/lock")
	await click("blade/skill_3")
	await get_tree().create_timer(.66).timeout
	assert(o.encounter[20][6]==3 and o.encounter[20][9])
	if DisplayServer.get_name()!="headless":await get_tree().create_timer(1.).timeout
	await shot("alvoD")
	await click("blade/skill_0")
	await get_tree().create_timer(.11).timeout
	assert(o.drive.serial>0 and o.encounter[0]<145)
	await shot("golpeD")
	await get_tree().create_timer(.63).timeout
	await click("social/strike")
	await get_tree().create_timer(.14).timeout
	var a=o.avatars[o.local_id]
	assert(a.current=="Blade/Orbit" or DisplayServer.get_name()!="headless")
	await shot("espadasD")
	await get_tree().create_timer(.6).timeout
	await click("social/windup",false)
	await get_tree().create_timer(.32).timeout
	await click("social/roll")
	g.hud.touch(4,Vector2.ZERO,false)
	assert(o.drive.charging==-1)
	print("12-SLOT ARMORY, 6 SPECIAL MODELS, BIND, LOCK, SUMMON, TECHNIQUE, ORBIT, CANCEL PASS")
	get_tree().quit()
func shot(label):
	if DisplayServer.get_name()=="headless":return
	for j in (3 if label in ["armasD","tecnicasD"] else 1):await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_jpg("res://previas/"+label+".jpg",.94)==OK)
