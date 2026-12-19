extends SceneTree
const Identity=preload("res://identity.gd")
func _initialize():
	var record={"emailVerified":false,"email":"test@example.invalid","localId":"uid1"}
	var result={"users":[record]}
	assert(Identity.verified(result)=="")
	record.emailVerified=true
	var uid=Identity.verified(result)
	assert(uid!="")
	record.disabled=true
	assert(Identity.verified(result)=="")
	var db=ConfigFile.new()
	db.set_value("A","hero",{})
	assert(Identity.resolve(db,"A",uid,true)=="A")
	db.set_value("A","uid",uid)
	assert(Identity.resolve(db,"B",uid,true)=="")
	assert(Identity.resolve(db,"A","other",true)=="")
	assert(Identity.resolve(db,"B",uid,false)=="A")
	assert(Identity.resolve(db,"B","unknown",false)=="")
	print("IDENTITY LOGIC PASS")
	quit()
