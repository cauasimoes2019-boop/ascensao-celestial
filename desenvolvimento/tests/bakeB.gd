extends SceneTree
func _initialize():
	call_deferred("bake")
func bake():
	var g=load("res://arena.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.path.data.quality=0
	g.path.data.low=true
	var data="extends RefCounted\n# Baseline props shared by all quality settings. Regenerate with tests/bakeB.gd.\nconst PROPS=[\n"
	for z in 10:
		var p=preload("res://province.gd").new()
		p.make(g,z)
		data+="["
		for m in p.get_children():
			var id=m.get_meta("obstacle","")
			if id not in ["Tree","Cherry","Bamboo","Weaver","TeaHouse","Pagoda","Pavilion"]:continue
			var v=Vector2(m.position.x,m.position.z)/Vector2(.78,.82)
			if absf(v.x)<2. or absf(v.y)<2. or absf(v.x)>54 or absf(v.y)>42 or absf(m.position.y-p.height_at(m.position))>.8:continue
			var radius=clampf(m.scale.x*.42,.3,.58) if id in ["Tree","Cherry","Bamboo"] else 1.41*m.scale.x
			if v in p.X.trees(z) or p.X.near(z,v+p.X.C)>=0:continue
			data+="Vector3(%.2f,%.2f,%.2f),"%[v.x,v.y,radius]
		data+="],\n"
		p.free()
	FileAccess.open("res://solids.gd",FileAccess.WRITE).store_string(data+"]\n")
	quit()
