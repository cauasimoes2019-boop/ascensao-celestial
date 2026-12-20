extends RefCounted
var mail=LineEdit.new()
var password=LineEdit.new()
var busy=false
var note=""
var confirm=""
func bind(h):
	h.editor_field(mail,"E-mail")
	mail.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	h.editor_field(password,"Senha")
	password.secret=true
	password.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_PASSWORD
func clear():
	password.clear()
	mail.clear()
	confirm=""
	note=""
func draw(h,x,y):
	var o=h.game.online
	h.txt("Conta Jade",x,y+139,42,h.CREAM,false,h.TITLE)
	h.txt(o.name_tag+"   •   "+("E-mail vinculado" if o.linked else "Acesso por chave"),x,y+187,22,h.GOLD)
	if o.api=="":
		h.txt("E-mail indisponível neste servidor.",x,y+252,22,h.FAINT)
		h.txt("Guarde sua chave de recuperação.",x,y+292,21,h.FAINT)
	else:
		mail.position=Vector2(x,y+207)
		password.position=Vector2(x,y+286)
		for f in [mail,password]:
			f.size=Vector2(502,66)
			f.show()
		h.pair(x,y+367,"Cadastrar","email/signup","Vincular perfil","email/link",true)
		h.pair(x,y+445,"Recuperar perfil","email/login","Redefinir senha","email/reset")
		h.button(Rect2(x,y+520,502,38),"Reenviar confirmação de e-mail","email/resend",false,18)
		h.txt(note.left(48),x,y+580,18,h.JADE)
		h.txt(note.substr(48,48),x,y+600,18,h.JADE)
	if o.status!="Conectado" and o.status!="":h.txt(o.status,x,y+606,18,h.GOLD)
	h.pair(x,y+619,"Voltar","net/lobby","Gerar chave","backup_online")
func post(o,method,payload):
	var req=HTTPRequest.new()
	o.add_child(req)
	req.timeout=12
	req.max_redirects=0
	req.body_size_limit=32768
	var url=preload("res://identity.gd").URL+method+"?key="+o.api.uri_encode()
	if req.request(url,["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(payload))!=OK:
		req.queue_free()
		return {}
	var reply=await req.request_completed
	req.queue_free()
	if reply[0]!=HTTPRequest.RESULT_SUCCESS or reply[1]!=200:return {}
	var obj=JSON.parse_string(reply[3].get_string_from_utf8())
	return obj if obj is Dictionary else {}
func act(o,op):
	if busy or not o.active or o.endpoint!=o.PUBLIC_URL or o.api=="":return
	var address=mail.text.strip_edges()
	if not address.contains("@") or (op!="reset" and password.text.length()<8):
		note="Confira seu e-mail e a senha de 8 ou mais caracteres."
		return
	if op in ["login","link"] and confirm!=op+address:
		confirm=op+address
		note="Confirme para vincular este personagem." if op=="link" else "Guarde a chave atual. Toque de novo para trocar o perfil."
		return
	confirm=""
	busy=true
	note="Aguarde…"
	var session=o.ws
	var data={"email":address}
	if op=="reset":data.requestType="PASSWORD_RESET"
	else:
		data.password=password.text
		data.returnSecureToken=true
	password.clear()
	var result=await post(o,{"signup":"signUp","link":"signInWithPassword","login":"signInWithPassword","reset":"sendOobCode","resend":"signInWithPassword"}[op],data)
	data.clear()
	if o.ws==session and o.active and o.g.scene=="account":
		if op=="reset":note="Confira sua caixa de entrada se o endereço estiver cadastrado."
		elif not result.has("idToken"):note="Não foi possível autenticar. Confira os dados."
		elif op in ["signup","resend"]:
			var sent=await post(o,"sendOobCode",{"requestType":"VERIFY_EMAIL","idToken":result.idToken})
			note="Confirme o e-mail e depois use Vincular perfil." if sent.has("email") else "Falha no envio. Tente novamente."
		else:
			o.send({"t":"identity","token":result.idToken,"link":op=="link"})
			note="Validando a conta…"
	busy=false
