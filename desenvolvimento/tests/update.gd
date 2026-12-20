extends Node
func run(g,mode):
	var u=get_node("/root/Updates")
	if mode=="fetch":
		u.url="http://127.0.0.1:18936/"
		u.check()
		await u.req.request_completed
		print("OFFER ",u.state," ",u.message)
		assert(u.state=="available")
		assert(u.verified(u.envelope.replace("0.10.0","0.2.3")).is_empty())
		u.state="downloading"
		u.complete(HTTPRequest.RESULT_SUCCESS,200,[],PackedByteArray([1,2,3]))
		assert(u.state=="error" and not FileAccess.file_exists(u.path(0)))
		u.state="available"
		u.install()
		await u.req.request_completed
		assert(u.state=="restart")
		print("DOWNLOAD PASS ",u.state)
	elif mode=="reload":
		u.activate()
		assert(u.current==1000)
		print("LOAD PASS ",u.current_name)
		u.confirm_start()
	elif mode=="public":
		u.check()
		await u.req.request_completed
		print("ONLINE ",u.state)
		if u.state=="available":
			u.install()
			await u.req.request_completed
			print("ONLINE PACK ",u.state)
	elif mode=="damaged":
		u.activate()
		assert(u.current==800 and u.state=="fallback")
		print("RECOVERY PASS")
	elif mode=="panel":
		g.change("updates")
		u.url="http://127.0.0.1:18936/"
		u.check()
		await u.req.request_completed
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("../atualizar.png")
	get_tree().quit()
