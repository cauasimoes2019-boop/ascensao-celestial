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
	await click("trail/help")
	g._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(g.online.compass.sheet=="")
	g.hud.touch(2,Vector2(204,g.hud.h-153),true)
	await get_tree().create_timer(.45).timeout
	g.hud.touch(2,Vector2.ZERO,false)
	await click("trail/map")
	await click("trail/go1")
	await get_tree().create_timer(.8).timeout
	assert(g.online.zone==1 and g.online.compass.nodes.size()==2)
	var d=g.online.drive
	var actor=g.online.avatars[g.online.local_id]
	assert(actor.anim.has_animation("Field/Rise"))
	g.hud.touch(1,Vector2(220,g.hud.h-153),true)
	g.hud.touch(3,Vector2(785,342),true)
	g.hud.drag(3,Vector2(811,379))
	await click("social/strike")
	await get_tree().create_timer(.19).timeout
	g.hud.touch(1,Vector2.ZERO,false)
	g.hud.touch(3,Vector2.ZERO,false)
	assert(d.point.x>5.55 and d.pitch>0 and g.online.turn<0 and d.serial>=1)
	await get_tree().create_timer(.35).timeout
	await click("social/windup",false)
	await get_tree().create_timer(.68).timeout
	assert(d.buildup>.5 and actor.current=="Field/Draw")
	g.hud.touch(4,Vector2.ZERO,false)
	await get_tree().create_timer(.3).timeout
	assert(d.kind=="break")
	await click("social/guard")
	await get_tree().create_timer(.2).timeout
	assert(d.guard>0)
	await click("social/roll")
	await get_tree().create_timer(.15).timeout
	assert(d.cooldown>0)
	await click("trail/tools")
	await click("trail/jump")
	await get_tree().create_timer(.25).timeout
	assert(d.was_air and actor.position.y>.1)
	await get_tree().create_timer(1.2).timeout
	assert(not d.was_air)
	await click("social/bolt")
	await get_tree().create_timer(1.3).timeout
	await click("social/strike",false)
	await get_tree().create_timer(8.).timeout
	g.hud.touch(4,Vector2.ZERO,false)
	assert(g.online.hero.trail.step==3)
	await click("trail/bless")
	await get_tree().create_timer(.45).timeout
	assert(g.online.hero.trail.step==4)
	await click("trail/quick")
	assert(g.scene=="life")
	await click("gate/index")
	await click("gate/tab19")
	await click("social/enter")
	await get_tree().create_timer(.6).timeout
	assert(g.online.zone==1)
	await click("trail/tools")
	await click("trail/chat")
	await click("social/roam")
	for i in range(2,10):
		await click("trail/map")
		await click("trail/go"+str(i))
		await get_tree().create_timer(.5).timeout
		assert(g.online.zone==i)
	print("SIMULTANEOUS MOVE, CAMERA, HIT, CHARGE, BLOCK, ROLL, JUMP, MAP, HOLD, TUTORIAL, CULTIVATION, CHAT, 10 REGIONS PASS")
	get_tree().quit()
