extends SceneTree
var scene
var failures:=0
func _initialize():
	call_deferred("run")
func check(ok:bool,msg:String):
	if not ok:
		failures+=1
		push_error(msg)
func click(x:float,y:float):
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=Vector2(x,y)
		e.global_position=e.position
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		root.push_input(e,true)
func visit(i:int):
	click(125+212*i,630)
func action(i:int):
	click(900,350+57*i)
func restart():
	click(970,682)
func run():
	root.size=Vector2i(1100,720)
	scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	check(scene.phase==0 and scene.residents()==[1],"Morning hall schedule")
	visit(4)
	check(scene.residents()==[2],"Morning parlor schedule")
	visit(1)
	check(scene.residents()==[0],"Morning kitchen schedule")
	visit(0)
	check(scene.residents()==[1] and scene.phase==0,"Visit order does not advance phase")
	visit(1); action(1)
	check(scene.phase==1 and scene.mundane=="three plates" and scene.residents()==[1],"Breakfast creates afternoon, alternate breakfast recorded")
	visit(2); action(0)
	check(scene.inside and scene.noticed and scene.phase==1 and scene.residents().is_empty(),"Mirror enters other landing without advancing clock")
	visit(4)
	check(scene.inside and scene.room==2,"Room changes gated inside portal")
	action(0)
	check(not scene.inside and scene.noticed and scene.phase==1,"Return from other landing")
	visit(3)
	check(scene.residents()==[0],"Afternoon resident independently scheduled")
	action(0); visit(4)
	check(scene.phase==2 and scene.residents()==[0,2],"Evening schedule and Emil absent")
	action(0)
	check(scene.finished and scene.ending=="THE THING YOU SAW" and scene.phase==3,"Observed route ending")
	restart()
	check(scene.phase==0 and not scene.noticed and not scene.finished and scene.mundane=="" and scene.room==0,"Restart resets all day state")
	visit(1); action(0)
	visit(3); action(1)
	check(scene.noon_choice=="counted the linen","Alternate chore")
	visit(4); action(0)
	check(scene.finished and scene.ending=="AN ORDINARY MONDAY" and not scene.noticed,"Mundane route ending")
	restart()
	visit(1); action(0); visit(3); action(0); visit(4); action(1)
	check(scene.ending=="THE EMPTY CHAIR","Optional question affects evening exchange")
	restart()
	visit(1); action(0); visit(2); action(0); action(0); visit(3); action(0); visit(4); action(1)
	check(scene.ending=="A SMALL SECRET" and scene.noticed,"Private secret ending")
	restart()
	check(scene.phase==0 and scene.room==0 and not scene.finished and not scene.inside,"Final restart")
	if failures==0: print("QUIET LANDING VIEWPORT TEST PASSED")
	quit(1 if failures else 0)
