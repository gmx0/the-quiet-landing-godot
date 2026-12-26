extends Node2D

const ROOMS = ["Hall","Kitchen","Bathroom","Landing","Parlor"]
const TIMES = ["08:00  /  MORNING","13:00  /  AFTERNOON","18:00  /  EVENING","21:00  /  NIGHT"]
const TASKS = ["Make breakfast in the kitchen.","Fold laundry or count linen upstairs.","Bring your day to a close in the parlor.","The daily routine is finished."]
const NAMES = ["Ada","Emil","Mr Fen"]
const SCHEDULES = [[1,0,4],[3,1,4],[4,-1,4],[4,-1,4]]
const NPC_COLORS = [Color("#d8a576"),Color("#85aaa8"),Color("#b8a1b6")]
const TEXT = Color("#e7d8b8")
const MUTED = Color("#c3b6a3")
const ACCENT = Color("#c4d997")
const BORDER = Color("#647a76")
var phase := 0
var room := 0
var noticed := false
var inside := false
var finished := false
var mundane := ""
var noon_choice := ""
var ending := ""
var message_line := "Another Monday. Ada has left the kettle on."
var font: Font
var cursor_x := 350.0
var cursor_target := 350.0

func _ready():
	font = ThemeDB.fallback_font
	queue_redraw()

func restart():
	phase=0
	room=0
	noticed=false
	inside=false
	finished=false
	mundane=""
	noon_choice=""
	ending=""
	message_line="Another Monday. Ada has left the kettle on."
	cursor_x=350
	cursor_target=350
	queue_redraw()

func residents() -> Array[int]:
	var present: Array[int] = []
	if inside: return present
	for i in range(3):
		if SCHEDULES[phase][i]==room: present.append(i)
	return present

func go_to(r:int):
	if finished or inside: return
	room=clampi(r,0,4)
	cursor_x=65
	cursor_target=320
	var people := residents()
	var line := ["The runner smells of old cedar.","A kettle hums on the low stove.","The tiles are cold underfoot.","The upstairs passage is unusually quiet.","Someone has left a book face down."][room] as String
	if people.size()>0:
		line += " " + NAMES[people[0]] + " is here."
	match room:
		0:
			if phase>=1: line="The west stairs now rise toward the east. No one mentions it."
		2:
			if phase==1 and not noticed: line="The mirror shows a corridor, though the wall behind it is solid."
		3:
			if phase>=2: line="Emil's slippers are here. Nobody remembers seeing him leave."
	message_line=line
	queue_redraw()

func actions() -> Array[String]:
	if finished: return ["Restart the day",""]
	if inside: return ["Step back through the mirror",""]
	if phase==0 and room==1: return ["Make tea and toast","Set three breakfast plates"]
	if phase==1 and room==3: return ["Fold the laundry","Count the spare linen"]
	if phase==1 and room==2 and not noticed: return ["Look through the mirror","Leave the mirror alone"]
	if phase==2 and room==4:
		if noticed: return ["Tell Ada what you saw","Keep it to yourself"]
		return ["Share the evening tea","Ask after Emil"]
	return ["Look around",""]

func perform(index:int):
	if actions()[index].is_empty(): return
	if finished:
		restart()
		return
	if inside:
		inside=false
		message_line="Back in the bathroom. The mirror now shows your face."
		queue_redraw()
		return
	if phase==0 and room==1:
		mundane="tea and toast" if index==0 else "three plates"
		phase=1
		message_line="Breakfast is finished. Ada says the linen needs attention upstairs."
	elif phase==1 and room==2 and not noticed:
		if index==0:
			noticed=true
			inside=true
			message_line="The other landing has no windows. A chair is balanced in midair."
		else:
			message_line="You leave the perfectly ordinary mirror alone."
	elif phase==1 and room==3:
		noon_choice="folded the towels" if index==0 else "counted the linen"
		phase=2
		message_line="The clock chimes six. Tea is waiting in the parlor."
	elif phase==2 and room==4:
		if noticed and index==0:
			ending="THE THING YOU SAW"
			message_line="Ada stirs her tea. 'There has never been a mirror in that bathroom.'"
		elif noticed:
			ending="A SMALL SECRET"
			message_line="Ada thanks you for the linen. You decide not to mention the other landing."
		elif index==1:
			ending="THE EMPTY CHAIR"
			message_line="Mr Fen looks surprised. 'Emil? We only ever set two places here.'"
		else:
			ending="AN ORDINARY MONDAY"
			message_line="Ada thanks you. Mr Fen turns a page. The third cup remains untouched."
		phase=3
		finished=true
	else:
		var people := residents()
		if people.size()>0:
			match people[0]:
				0: message_line="Ada says, 'It is nice when a day goes to plan.'"
				1: message_line="Emil asks, 'Did the corridor always have so many steps?'"
				2: message_line="Mr Fen says, 'This house has always been just the right size.'"
		else:
			message_line="Nothing seems out of place. At least, nothing you can name."
	queue_redraw()

func room_rect(i:int)->Rect2:
	return Rect2(26+212*i,607,200,49)

func action_rect(i:int)->Rect2:
	return Rect2(749,326+57*i,325,49)

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_R: restart()
		elif e.keycode==KEY_E: perform(0)
		elif e.keycode==KEY_Q: perform(1)
		elif e.keycode>=KEY_1 and e.keycode<=KEY_5: go_to(e.keycode-KEY_1)
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for i in range(5):
			if room_rect(i).has_point(e.position): go_to(i); return
		for i in range(2):
			if action_rect(i).has_point(e.position): perform(i); return
		if Rect2(909,665,165,36).has_point(e.position): restart()

func _process(delta):
	if cursor_x!=cursor_target:
		cursor_x=move_toward(cursor_x,cursor_target,delta*260)
		queue_redraw()

func txt(at:Vector2,s:String,size:int=19,color:Color=TEXT):
	draw_string(font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func box(r:Rect2,col:Color,edge:Color=BORDER):
	draw_rect(r,col)
	draw_rect(r,edge,false,2)

func tile(x:float,y:float,w:float,h:float,color:Color):
	draw_rect(Rect2(x,y,w,h),color)

func sprite(x:float,y:float,coat:Color,player:bool=false):
	# 8-pixel geometry creates a unique paper-doll sprite with no external art.
	tile(x-16,y-48,32,48,Color("#233333"))
	tile(x-12,y-48,24,20,Color("#d3b092"))
	tile(x-12,y-52,24,8,Color("#574b42"))
	tile(x-16,y-28,32,24,coat)
	tile(x-8,y-40,4,4,Color("#28302d"))
	tile(x+4,y-40,4,4,Color("#28302d"))
	tile(x-12,y-4,8,12,Color("#263333"))
	tile(x+4,y-4,8,12,Color("#263333"))
	if player: tile(x-5,y-65,10,6,ACCENT)

func furniture(x:float,y:float,w:float,h:float,col:Color):
	tile(x,y,w,h,Color("#222b2c"))
	tile(x+4,y+4,w-8,h-12,col)
	tile(x+8,y+8,w-16,4,col.lightened(.22))

func room_art():
	var base := Color("#4e5550") if not inside else Color("#393f4a")
	box(Rect2(26,106,700,367),Color("#304144"))
	for y in range(182,461,28):
		for x in range(36,716,34):
			var alternate:=((x/34+y/28) as int)%2==0
			tile(x,y,31,25,base if alternate else base.darkened(.14))
	tile(36,117,680,61,Color("#49585a"))
	tile(36,170,680,7,Color("#75817a"))
	var title: String = "THE OTHER LANDING" if inside else ROOMS[room].to_upper()
	txt(Vector2(48,147),title,23)
	if inside:
		for i in range(5): furniture(95+100*i,220-i*13,65,23,Color("#85889c"))
		furniture(508,195,60,35,Color("#5e6e78"))
		furniture(522,165,36,36,Color("#777987"))
		tile(42,409,680,14,Color("#202b32"))
	elif room==0:
		furniture(110,204,147,57,Color("#72584d"))
		furniture(486,204,171,57,Color("#6c5447"))
		for i in range(6):
			var sx := 368 + i*30 if phase==0 else 368-i*30
			furniture(sx,189+i*15,56,18,Color("#907963"))
		tile(200,344,320,66,Color("#746358"))
	elif room==1:
		furniture(64,190,272,65,Color("#92846f"))
		furniture(78,195,80,46,Color("#667e76"))
		furniture(215,192,88,48,Color("#a78f65"))
		tile(244,194,26,20,Color("#afc1b8"))
		furniture(374,269,211,115,Color("#8b6d50"))
		for i in range(3): tile(411+51*i,287,23,16,Color("#ded4b5"))
	elif room==2:
		furniture(78,204,206,79,Color("#a2b3ab"))
		furniture(487,208,149,91,Color("#7d938c"))
		tile(525,217,78,59,Color("#354c58") if phase==1 and not noticed else Color("#7d9d9f"))
		if phase==1 and not noticed:
			for i in range(4): tile(535+i*9,225+i*10,50-i*10,7,Color("#9292a0"))
		furniture(305,196,105,54,Color("#bbc4ad"))
	elif room==3:
		furniture(93,190,212,107,Color("#8a7662"))
		for i in range(3): furniture(107,201+29*i,185,24,Color("#b4a38a"))
		for i in range(6):
			furniture(483-i*19 if phase>=1 else 389+i*19,197+i*15,100,15,Color("#826d59"))
		if phase>=2: tile(576,339,18,9,Color("#ba9677")); tile(603,339,18,9,Color("#ba9677"))
	elif room==4:
		furniture(65,219,157,86,Color("#756575"))
		furniture(547,219,148,86,Color("#756575"))
		furniture(273,253,193,109,Color("#886b53"))
		for i in range(3): tile(304+53*i,276,17,17,Color("#d4cab3"))
	for i in range(residents().size()):
		var who := residents()[i]
		var pos := Vector2(510+66*i,333)
		sprite(pos.x,pos.y,NPC_COLORS[who])
		txt(pos+Vector2(-25,26),NAMES[who],15)
	sprite(26+cursor_x,422,Color("#b8b991"),true)
	txt(Vector2(26+cursor_x-17,449),"YOU",15,ACCENT)

func _draw():
	if font==null: return
	draw_rect(Rect2(0,0,1100,720),Color("#172325"))
	txt(Vector2(26,46),"THE QUIET LANDING",35)
	txt(Vector2(26,78),"A day in a house that remembers you differently.",21,MUTED)
	txt(Vector2(748,46),TIMES[phase],23,ACCENT)
	room_art()
	box(Rect2(748,106,326,199),Color("#263839"))
	txt(Vector2(763,138),"TODAY",20,ACCENT)
	# Keep sentences short enough for the panel.
	var tasks: Array = [["Make breakfast","in the kitchen."],["Finish the linen","on the landing."],["Visit Ada for tea","in the parlor."],["The day is complete.","Restart to try another path."]][phase]
	txt(Vector2(763,169),tasks[0],19)
	txt(Vector2(763,193),tasks[1],19)
	txt(Vector2(763,226),"RESIDENTS HERE",17,MUTED)
	var people:=residents()
	var line: String="Nobody" if people.is_empty() else NAMES[people[0]]
	if people.size()>1: line += "  /  "+NAMES[people[1]]
	txt(Vector2(763,253),line,21)
	txt(Vector2(763,283),"Routine changes at each chore.",16,MUTED)
	for i in range(2):
		var a:=actions()[i]
		if a!="":
			box(action_rect(i),Color("#40534b"),ACCENT if i==0 else BORDER)
			txt(action_rect(i).position+Vector2(13,30),("%s  %s" % ["E" if i==0 else "Q",a]),17)
	txt(Vector2(749,470),"Mirror: "+("seen" if noticed else "unremarked"),18,ACCENT if noticed else MUTED)
	box(Rect2(26,487,1048,104),Color("#233437"))
	txt(Vector2(42,516),ending if finished else "HOUSE NOTES",18,ACCENT)
	txt(Vector2(42,548),message_line,20)
	if finished: txt(Vector2(42,574),"Breakfast: "+mundane+"   /   Afternoon: "+noon_choice,16,MUTED)
	else: txt(Vector2(42,574),"Visit rooms freely. Doing a chore moves the clock.",16,MUTED)
	for i in range(5):
		box(room_rect(i),Color("#44574e") if i==room else Color("#2a3c3c"),ACCENT if i==room else BORDER)
		txt(room_rect(i).position+Vector2(12,30),"%d  %s" % [i+1,ROOMS[i]],20)
	box(Rect2(909,665,165,36),Color("#2a3c3c"))
	txt(Vector2(922,690),"RESTART [R]",19)
	txt(Vector2(26,690),"Click rooms and actions, or 1-5 / E / Q. No time limit.",18,MUTED)
	for y in range(2,720,4):
		draw_rect(Rect2(0,y,1100,1),Color(0,0,0,.08))
