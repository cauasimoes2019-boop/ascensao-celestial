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

# This is an additional project-binding check. It is not a signature verification.
# The provider's authenticated accounts:lookup response must also succeed.
static func belongs(token:String,project:String)->bool:
	if project.is_empty():return false
	var parts=token.split(".")
	if parts.size()!=3:return false
	var payload=parts[1].replace("-","+").replace("_","/")
	while payload.length()%4:payload+="="
	var claims=JSON.parse_string(Marshalls.base64_to_utf8(payload))
	return claims is Dictionary and claims.get("aud")==project and claims.get("iss")=="https://securetoken.google.com/"+project
