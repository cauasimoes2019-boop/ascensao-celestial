extends RefCounted
# Never expose snapshots over the game socket.
var due=0
var remote=OS.get_environment("JADE_BACKUP_DIR")
var dirty=false
var next_retry=0
func save_copy(path,slot):
	var dest=path.path_join("jade-%02d.cfg"%slot)
	var tmp=dest+".new"
	if DirAccess.make_dir_recursive_absolute(path)!=OK:return false
	if DirAccess.copy_absolute(ProjectSettings.globalize_path("user://heroes.cfg"),tmp)!=OK:return false
	var check=ConfigFile.new()
	if check.load(tmp)!=OK or check.get_sections().is_empty():return false
	return DirAccess.rename_absolute(tmp,dest)==OK
func tick(now):
	if not dirty or now<due or now<next_retry:return
	next_retry=now+60
	var root=ProjectSettings.globalize_path("user://snapshots")
	if not save_copy(root,(now/900)%24):
		push_warning("Falha na cópia local de personagens")
		return
	if remote!="" and (not remote.is_absolute_path() or not save_copy(remote,(now/3600)%24)):
		push_warning("Destino de backup adicional indisponível")
		return
	due=now+900
	dirty=false
