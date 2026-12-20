extends Node
# The Android shell starts this autoload before loading the main scene.
const SOURCE="https://raw.githubusercontent.com/cauasimoes2019-boop/ascensao-celestial/main/jade2/"
const RELEASE="https://github.com/cauasimoes2019-boop/ascensao-celestial"
const ENGINE=3
const BASE=800
const LIMIT=32*1024*1024
const PUB="""-----BEGIN PUBLIC KEY-----
MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEAwQJNM00S93o2f8CPzVul
7043hlnCjILi0+oJm16VKZpkKvW4I8Z+ZhxrhjKNBo/VI7FJQZLDOGtFJGyZ55L3
ECv4vvUTpClYkErJWfjzPkncIiDzXWZ8Y6vcRlbmx1a1nsWreN4EHr5mRFkxrrGG
OoV6ognFgOc5bY8oH0FQNwL0SuzYf6fxXo9qtCjjsP0jBHUad56B12Gme8VvqhhQ
XaxkxVoG6bocWPH+wZoZPMkRNAitJOJ8IJl3FvBEsZe1BvAvFkTy8L8KjNijAzKc
daI6z9oERSC3d9mLQxWa+RQvVg70hr4kqDDF5Ck3pZB/aOYuEYgHSS3dDMO69UIY
dVZOMyzbFQihSo+tmHCwQeMzi3WXSbmW6YfgyUaWLzPB/YLqJHh3M6U2KgkANBog
lWEXFv0twhRSk38/iS0EiQqH1lY69RO4DLVWjvucyWUJt3s87ClMIr/G9tyM0PN/
F6BgHbeEMf9hRdiAIdpUZEyyeouxauTYHfpXKVObmtwTAgMBAAE=
-----END PUBLIC KEY-----
"""
var current=BASE
var current_name="0.8.0"
var state="idle"
var message="Verifique se há um novo pacote."
var offer={}
var envelope=""
var req=HTTPRequest.new()
var selected=-1
var url=SOURCE
var cfg=ConfigFile.new()
var testing=false

func _ready():
	testing=OS.has_feature("editor") and OS.get_cmdline_user_args().size()>0
	add_child(req)
	req.timeout=25
	req.max_redirects=0
	req.accept_gzip=false
	req.request_completed.connect(complete)
	if testing: return
	activate()
	if state!="fallback": check.call_deferred()

func verified(raw):
	if raw.length()>16384: return {}
	var doc=JSON.parse_string(raw)
	if not doc is Dictionary or not doc.get("payload") is String or not doc.get("signature") is String: return {}
	var key=CryptoKey.new()
	if key.load_from_string(PUB,true)!=OK: return {}
	var digest=doc.payload.sha256_buffer()
	var sig=Marshalls.base64_to_raw(doc.signature)
	if not Crypto.new().verify(HashingContext.HASH_SHA256,digest,sig,key): return {}
	var m=JSON.parse_string(doc.payload)
	if not m is Dictionary or m.get("app")!="br.celestial.mirante.jade.nova": return {}
	for field in ["build","engine","bytes"]:
		if typeof(m.get(field)) not in [TYPE_FLOAT,TYPE_INT]: return {}
		m[field]=int(m[field])
	if not m.get("sha256") is String or m.sha256.length()!=64: return {}
	if not m.get("version") is String or not m.get("notes") is String: return {}
	if m.bytes>LIMIT or m.bytes<=0 or m.build<200: return {}
	return m

func path(slot):
	return "user://conteudo-"+str(slot)+".pck"

func valid_pack(m,slot):
	if m.is_empty() or m.engine!=ENGINE or m.build<=BASE: return false
	var file=FileAccess.open(path(slot),FileAccess.READ)
	if not file or file.get_length()!=m.bytes: return false
	file.close()
	return FileAccess.get_sha256(path(slot))==m.sha256

func status(next,detail):
	state=next
	message=detail

func activate():
	if cfg.load("user://canal.cfg")!=OK: return
	var trial=int(cfg.get_value("slots","next",-1))
	var active=int(cfg.get_value("slots","active",-1))
	if trial>=0:
		cfg.set_value("slots","next",-1)
		cfg.set_value("slots","pending",true)
		if cfg.save("user://canal.cfg")!=OK: return
	elif cfg.get_value("slots","pending",false):
		status("fallback","Versão anterior restaurada.")
		cfg.set_value("slots","pending",false)
		cfg.save("user://canal.cfg")
	for slot in [trial,active]:
		if slot not in [0,1]: continue
		var m=verified(cfg.get_value("files",str(slot),""))
		if not m.is_empty() and m.build<=BASE:continue
		if valid_pack(m,slot) and ProjectSettings.load_resource_pack(path(slot),true):
			selected=slot
			current=m.build
			current_name=m.version
			break
		status("fallback","O pacote falhou. Versão anterior mantida.")

func confirm_start():
	if selected>=0:
		cfg.set_value("slots","active",selected)
		cfg.set_value("slots","pending",false)
		cfg.save("user://canal.cfg")

func check():
	if state in ["checking","downloading","restart"]: return
	status("checking","Consultando o canal do jogo…")
	req.body_size_limit=16384
	if req.request(url+"canal.json")!=OK: error()

func error():
	status("error","Sem conexão com o canal. Você pode jogar.")

func install():
	if state!="available": return
	status("downloading","Baixando o novo conteúdo…")
	req.body_size_limit=offer.bytes
	if req.request(url+"jade-"+str(offer.build)+".pck")!=OK: error()

func complete(result,code,_headers,body):
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		error()
		return
	if state=="checking":
		envelope=body.get_string_from_utf8()
		offer=verified(envelope)
		if offer.is_empty(): status("error","Assinatura inválida. Versão mantida.")
		elif offer.engine>ENGINE: status("native","Esta versão requer um novo APK.")
		elif offer.build<=current or offer.engine!=ENGINE: status("ok","Você está na versão mais recente.")
		else: status("available","Novo conteúdo • "+offer.version)
	elif state=="downloading":
		var slot=0 if selected!=0 else 1
		var hash=HashingContext.new()
		hash.start(HashingContext.HASH_SHA256)
		hash.update(body)
		if body.size()!=offer.bytes or hash.finish().hex_encode()!=offer.sha256:
			status("error","Download incompleto. Versão mantida.")
			return
		var file=FileAccess.open(path(slot),FileAccess.WRITE)
		if not file:
			status("error","Sem espaço para gravar a atualização.")
			return
		file.store_buffer(body)
		file.close()
		if not valid_pack(offer,slot):
			status("error","Falha ao conferir o arquivo salvo.")
			return
		cfg.set_value("files",str(slot),envelope)
		cfg.set_value("slots","next",slot)
		if cfg.save("user://canal.cfg")!=OK:
			status("error","Não foi possível preparar a atualização.")
			return
		status("restart","Feche e abra o jogo para ativar a versão "+offer.version+".")
