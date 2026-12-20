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
	var payload=Marshalls.utf8_to_base64(JSON.stringify({"aud":"jade-test","iss":"https://securetoken.google.com/jade-test"})).replace("=","").replace("+","-").replace("/","_")
	var token="header."+payload+".signature"
	assert(Identity.belongs(token,"jade-test"))
	assert(not Identity.belongs(token,"other-project"))
	assert(not Identity.belongs("bad","jade-test"))
	assert(not Identity.belongs(token,""))
	print("IDENTITY LOGIC PASS")
	quit()
