extends Node3D
const Geo=preload("res://shapes.gd")
const COAT=["c28d53","f3a346","b0c8db","263151","faf6e4","e6b746","fa8737","357e65","ea5633","69b78c","3095a0","8594aa"]
var wings=[]
var tails=[]
var body=Node3D.new()
var kind=0
func make(host,i,evolution,rare):
	host.add_child(self)
	add_child(body)
	kind=i
	var fur=COAT[i]
	var tip="ffda68" if rare else "b6fff3"
	var geo=Geo.new()
	var bird=i in [3,4,8]
	var scaled=i in [6,7,10]
	var head=Vector3(0,.59,.38)
	if bird:
		head.y+=.45 if i==4 else .13
		geo.beam(Vector3(0,.33,.08),head,.095,.063,fur)
		geo.beam(head,head+Vector3(0,-.03,.34),.075,.003,"f9bc54")
	elif scaled:
		head.y=.48
		for n in 9:
			var f=n/9.
			geo.rock(Vector3(.15*sin(5*f),.41-.23*f,.32-1.1*f),Vector3(.18,.23,.2)*(1.-f*.64),fur,7)
			if i==10:geo.beam(Vector3(.15*sin(5*f),.5-.23*f,.32-1.1*f),Vector3(.15*sin(5*f),.75-.35*f,.22-1.1*f),.07,.003,tip)
	else:
		geo.rock(Vector3(0,.37,0),Vector3(.22,.21,.43),fur,9)
		geo.rock(head+Vector3(0,-.055,.155),Vector3(.115,.09,.14),"f9dfbf")
		for side in [-1,1]:
			for end in [-1,1]:
				var p=Vector3(.128*side,.33,end*.22)
				geo.beam(p,p+Vector3(0,-.31,.04*end),.071,.042,fur)
			geo.beam(head+Vector3(side*.11,.09,0),head+Vector3(side*.18,.33,-.04),.079,.005,fur)
			if i==5:
				for k in 6:geo.rock(Vector3(side*.205,.39+.035*(k%2),.17-k*.07),Vector3.ONE*.037,"3f302b")
	if i==2 and rare:
		geo.rock(Vector3(0,.47,.19),Vector3(.31,.32,.32),"e2eff5",9)
		geo.rock(head+Vector3(0,-.038,.263),Vector3(.064,.048,.048),"0e2135",7)
		for s in [-1,1]:
			for k in 5:
				var start=Vector3(.14*s,.6-.053*k,.25)
				geo.beam(start,start+Vector3(s*(.12+.021*k),.17-.061*k,-.25),.108,.003,"75a7c9" if k%2 else "f2f2dd",5)
			geo.beam(head+Vector3(.074*s,.095,.04),head+Vector3(.175*s,.29,.003),.066,.004,"43788b",4)
	geo.rock(head,Vector3(.188,.177,.185),fur,9)
	for side in [-1,1]:
		geo.rock(head+Vector3(.125*side,.01,.14),Vector3.ONE*.034,tip)
		if i in [0,9,10]:
			var horn=head+Vector3(.1*side,.095,-.08)
			geo.beam(horn,horn+Vector3(.21*side,.42,-.1),.049,.004,"ffca63")
			geo.beam(horn+Vector3(.1*side,.2,-.05),horn+Vector3(.29*side,.29,.05),.03,.002,"fff6ab")
		if bird or i==6 or (evolution>=2 and not (i==2 and rare)):
			var wing=Geo.new()
			for n in 6:
				wing.beam(Vector3(0,0,.08-n*.025),Vector3(side*(.75-n*.065),.12,-.11-n*.11),.09,.009,tip if n%2 else fur,6,.45)
			var part=wing.build(body)
			part.position=Vector3(.13*side,.47,0)
			wings.append(part)
	for k in (3+evolution if i in [1,8] else 1):
		var tail=Geo.new()
		tail.beam(Vector3.ZERO,Vector3(0,.14,-.41),.05,.105,fur)
		tail.beam(Vector3(0,.14,-.41),Vector3(0,.31,-.65),.105,.005,tip)
		var piece=tail.build(body)
		piece.position=Vector3(0,.29,-.3)
		tails.append(piece)
	if rare:geo.ring(Vector3.UP*1.16,.25,.017,"ffdd70",18)
	geo.build(body)
	scale=Vector3.ONE*(.52+evolution*.09)
func animate(t):
	body.position.y=(.42 if kind in [3,4,6,8,10] else .055)+.047*sin(t*4)
	for k in wings.size():wings[k].rotation.z=(1 if k else -1)*sin(t*6)*.58
	for k in tails.size():tails[k].rotation.y=.18*sin(t*3+k*.5)+(k-(tails.size()-1)*.5)*.41
