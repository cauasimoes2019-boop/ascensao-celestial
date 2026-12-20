extends Node
func _ready():
	var g=load("res://arena.tscn").instantiate()
	add_child(g)
	await get_tree().process_frame
	g.set_process(false)
	g.hud.hide()
	g.hero.hide()
	g.rival.hide()
	g.camera.position=Vector3(0,1.79,7.1)
	g.camera.look_at(Vector3(0,1.25,0))
	g.camera.fov=34
	var actors=[]
	var path=OS.get_environment("JADE_FRAMES")
	var visual=DisplayServer.get_name()!="headless"
	for w in range(6,12):
		var a=preload("res://warrior.gd").new()
		a.make(g,false)
		a.customize(w%2,w%3,w%6,w%6,w%4,0)
		a.equip(w)
		a.position=Vector3(2.10*(w%3-1),0,0)
		a.rotation.y=.52
		a.anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		a.field_pose(0.,0.,.45,0.,0.,0.,false,false,false,0.,false,false,0.,1)
		assert(a.anim.has_animation(a.current) and a.current.begins_with("Blade/"))
		a.anim.stop()
		a.anim.play(a.current,0.)
		a.anim.advance(0.)
		var arm=a.shell.find_bone("ArmR")
		var before=a.shell.get_bone_pose_rotation(arm)
		a.anim.advance(.11)
		assert(not a.shell.get_bone_pose_rotation(arm).is_equal_approx(before))
		assert(a.special.get_bone_idx()>=0)
		for key in a.anim.get_animation_library("Blade").get_animation_list():
			var clip=a.anim.get_animation("Blade/"+key)
			assert(clip.get_track_count()>=10)
			for i in clip.get_track_count():
				assert(clip.track_get_key_count(i)==6)
				for j in 6:assert(clip.track_get_key_value(i,j).is_normalized())
		actors.append(a)
	for group in 2:
		for j in 6:actors[j].visible=j/3==group
		for frame in 16:
			for j in range(group*3,group*3+3):
				var actor=actors[j]
				actor.anim.seek(.49*frame/15.,true)
				actor.trail.visible=frame>=6 and frame<=8 and j in [1,2,3]
				actor.trail.rotation.y=(frame-7)*.44
			await get_tree().process_frame
			if visual:
				await RenderingServer.frame_post_draw
				var pic=get_viewport().get_texture().get_image()
				if frame==6:assert(pic.save_jpg("res://previas/poses%dD.jpg"%group,.94)==OK)
				if path!="":assert(pic.save_png(path+"/s%02d.png"%(16*group+frame))==OK)
	print("6 HAND AND CHEST ATTACHMENTS, 11 SKELETAL ATTACK CLIPS, 32 POSES PASS")
	get_tree().quit()
