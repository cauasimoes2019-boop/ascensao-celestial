extends Node
func _ready():
	if FileAccess.file_exists("user://preferencias.cfg") or FileAccess.file_exists("user://mirante.cfg"):
		push_error("Use um perfil temporário vazio")
		get_tree().quit(2)
		return
	var legacy=ConfigFile.new()
	legacy.set_value("jade","progress",{"low":true,"close":false,"mute":true})
	assert(legacy.save("user://preferencias.cfg")==OK)
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	g.set_process(false)
	assert(g.path.data.quality==0 and not g.path.data.close and g.path.data.mute)
	for q in [1,2,3,0]:
		g.path.activity("graphics")
		assert(g.path.data.quality==q and g.path.data.low==(q==0))
		assert(Engine.max_fps==(30 if q==0 else 60))
		g.path.data.quality=-1
		g.read_progress()
		assert(g.path.data.quality==q and g.path.data.mute and not g.path.data.close)
		var p=preload("res://province.gd").new()
		p.make(g,1)
		assert(p.grove.quality==q and p.grove.pieces.size()==5)
		assert(p.height_at(Vector3.ZERO)==0. and p.height_at(Vector3(-5.7,0,-6.1))>.2)
		for i in range(-31,32):
			assert(p.height_at(Vector3(i,0,0))==0. and p.height_at(Vector3(0,0,i))==0.)
		p.free()
	print("4 QUALITY MODES, PERSISTENCE, LOW MIGRATION, 5 MESHES, RELIEF AND ROADS PASS")
	get_tree().quit()
