extends Node
func _ready():
	var port=OS.get_environment("TEST_PORT")
	if not port.is_valid_int() or FileAccess.file_exists("user://preferencias.cfg"):
		get_tree().quit(2)
		return
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	await get_tree().create_timer(.45).timeout
	g.gate.destination="plaza"
	g.change("online")
	g.online.connect_server("ws://127.0.0.1:"+port)
	for i in 180:
		await get_tree().process_frame
		if g.scene=="plaza" and g.online.field.size()==2:break
	assert(g.scene=="plaza")
	g.online.compass.action(g.online,"go1")
	for i in 180:
		await get_tree().process_frame
		if g.online.zone==1 and g.online.field.size()==7:break
	assert(g.online.zone==1)
	g.hud.touch(3,Vector2(780,320),true)
	g.hud.drag(3,Vector2(873,320))
	g.hud.touch(3,Vector2(873,320),false)
	for i in 9:await RenderingServer.frame_post_draw
	var me=g.online.avatars[g.online.local_id]
	assert(me.mantle.visible and g.online.province.grove and g.online.enemy.visible)
	assert(get_viewport().get_texture().get_image().save_jpg("res://previas/jogo.jpg",.92)==OK)
	print("FIELD RENDER WITH LIVE LOCAL SESSION PASS")
	get_tree().quit()
