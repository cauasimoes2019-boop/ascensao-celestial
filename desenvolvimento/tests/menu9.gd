extends Node
var game={}
var JADE=Color.WHITE
var CREAM=Color.WHITE
var GOLD=Color.WHITE
var order_field=LineEdit.new()
var ids=[]
func button(_r,_t,id,_a=false,_b=0):ids.append(id)
func pair(_x,_y,_a,_b,_c,_d):pass
func txt(_s,_x,_y,_z,_c,_b=false):pass
func _ready():
	var gate=preload("res://gate.gd").new()
	var p={"root":5,"elements":[2,3],"level":18,"qi":0,"coin":100,"sect":0,"weapon":0,"rest":0,"karma":0,"ore":12,"wins":0,"boss":0,"forge":0,"dao":[0,0,0,0,0,0,0,0,0,0,0,0,0]}
	preload("res://pilgrim.gd").new().run(p)
	var lib=preload("res://ascension.gd")
	lib.init(p)
	lib.craft(p,2)
	game={"path":preload("res://path.gd").new(),"online":{"hero":JSON.parse_string(JSON.stringify(p))}}
	gate.page=19
	gate.ads=[["Sol",4,p.asc.bag[0],"test",false]]
	for i in 7:
		ids.clear()
		gate.pick=i
		gate.panel(self,0,0)
		assert(ids.size()>=7)
	order_field.free()
	print("SEVEN PANELS PASS")
	get_tree().quit()
