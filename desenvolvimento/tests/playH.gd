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
	assert(not o.compass.book.expanded)
	var b=o.compass.book
	assert(b.stage(o.hero)==0)
	var root=o.hero.root
	await shot("vilaH")
	await click("trail/help")
	await shot("diarioH")
	await click("trail/gather")
	await get_tree().create_timer(.44).timeout
	assert(b.stage(o.hero)==1)
	await click("ui/lian")
	await click("pulse/0")
	await get_tree().create_timer(.5).timeout
	assert(b.stage(o.hero)==2 and o.hero.root==root)
	await click("trail/help")
	await shot("raizH")
	await click("ui/tree")
	assert(o.compass.arsenal.tab==1)
	await shot("arvoreH")
	await click("blade/page_0")
	await click("blade/weapon_9")
	await shot("previaH")
	await get_tree().create_timer(.35).timeout
	assert(o.compass.arsenal.model.weapon==9 and o.hero.martial.weapon==0)
	await click("trail/close")
	assert(o.compass.arsenal.viewport==null)
	await click("trail/help")
	await click("ui/bag")
	await click("ui/channels")
	await shot("canaisH")
	await click("ui/pad")
	for j in 3:await click("ui/set"+str(j))
	var copy=preload("res://journal.gd").new()
	assert(copy.reach==2 and copy.size_id==2 and copy.sensitivity==2)
	await click("ui/set3")
	await click("trail/close")
	await click("trail/map")
	await shot("mapaH")
	await click("trail/go1")
	await get_tree().create_timer(.75).timeout
	assert(o.zone==1 and o.hero.root==root)
	assert(g.audio.streams.size()>=18)
	for sample in g.audio.streams.values():
		assert(sample.data.size()>4000 and sample.data.count(0)<sample.data.size()/2)
	g.audio.danger=3.
	g.audio.score(.05,g)
	assert(g.audio.fighting and g.audio.ambience!="")
	g.path.data.mute=true
	g.audio.score(.05,g)
	assert(g.audio.muted and g.audio.ambience=="")
	g.path.data.mute=false
	await click("social/strike",false)
	for k in 120:
		if o.hero.trail.step==3:break
		await get_tree().create_timer(.15).timeout
	g.hud.touch(4,Vector2.ZERO,false)
	assert(b.stage(o.hero)==4)
	await click("trail/bless")
	await get_tree().create_timer(.55).timeout
	assert(b.stage(o.hero)==5)
	await click("trail/help")
	await shot("viasH")
	var coin=o.hero.coin
	await click("ui/via1")
	assert(o.hero.asc.path==-1)
	await click("ui/via1")
	await get_tree().create_timer(.55).timeout
	assert(b.stage(o.hero)==6 and o.hero.coin==coin-5 and o.hero.asc.path==1 and root==o.hero.root)
	await click("trail/close")
	await click("trail/map")
	await click("trail/go0")
	await get_tree().create_timer(.8).timeout
	for idx in 3:
		if o.hero.ore>=3:break
		o.send({"t":"life","op":"gather","i":0})
		await get_tree().create_timer(.5).timeout
		if o.hero.ore<3:await get_tree().create_timer(8.1).timeout
	assert(o.hero.ore>=3)
	o.send({"t":"nine","op":"craft","i":0})
	await get_tree().create_timer(.6).timeout
	assert(o.hero.asc.bag.size()==1)
	await click("trail/help")
	await click("ui/bag")
	await click("ui/item0")
	await click("ui/wear")
	await get_tree().create_timer(.54).timeout
	assert(o.hero.asc.worn==o.hero.asc.bag[0].id)
	await shot("bolsaH")
	await click("ui/wear")
	await get_tree().create_timer(.54).timeout
	assert(o.hero.asc.worn=="")
	print("CRAFT, BAG, EQUIP, REMOVE PASS")
	print("AUDIO BANK, COMBAT, MUTE, BLESSING, PATH PASS")
	print("STORY, GATHER, LIAN, ROOT, TECHNIQUE, PREVIEW, CONTROLS, MAP PASS")
	get_tree().quit()
func shot(label):
	if DisplayServer.get_name()=="headless":return
	for j in 3:await RenderingServer.frame_post_draw
	assert(get_viewport().get_texture().get_image().save_jpg("res://previas/"+label+".jpg",.94)==OK)
