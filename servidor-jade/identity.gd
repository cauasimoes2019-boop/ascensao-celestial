extends RefCounted
const URL="https://identitytoolkit.googleapis.com/v1/accounts:"
static func verified(data):
	if not data is Dictionary or not data.get("users") is Array or data.users.size()!=1:return ""
	var record=data.users[0]
	if not record is Dictionary or record.get("emailVerified")!=true or record.get("disabled",false):return ""
	if not record.get("email") is String or not record.email.contains("@"):return ""
	if not record.get("localId") is String or record.localId.is_empty():return ""
	return record.localId.sha256_text()
static func resolve(profiles,key,uid,link):
	if uid.is_empty():return ""
	var owner=""
	for id in profiles.get_sections():
		if profiles.get_value(id,"uid","")==uid:
			owner=id
			break
	if not link:return owner
	if owner!="" and owner!=key:return ""
	if profiles.get_value(key,"uid",uid)!=uid:return ""
	return key
