extends Node3D
# every engine class that may be missing is reached by name: the script must load on any template
var out:PackedStringArray=[]
func say(s:String)->void:
	print(s); printerr(s)
func have(c:String)->bool: return ClassDB.class_exists(c)
var calls:Array=[]
var L
func new_state(libs:int, clean:bool):
	var s=ClassDB.instantiate("LuaState")
	s.open_libraries(libs)
	if clean:
		for g in ["dofile","loadfile","load","loadstring","require","collectgarbage"]: s.globals[g]=null
	return s
func iserr(r)->bool: return r is Object and r!=null and r.is_class("LuaError")
func short(r)->String:
	return ("ERR "+str(r.message if r.is_class("LuaError") and "message" in r else r)).left(150).replace("\n"," / ") if iserr(r) else str(r).left(150)
func _ready()->void:
	say("RENDERER "+str(RenderingServer.get_video_adapter_name()))
	for c in ["GDExtension","LuaState","LuaFunction","GLTFDocument","GLTFState"]: say("CLASS %s %s"%[c,have(c)])
	var dir:String=OS.get_executable_path().get_base_dir().path_join("mods/door")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mods="): dir=a.get_slice("=",1).path_join("door")
	if have("LuaState"): lua_tests(dir)
	load_files(dir)
	if DisplayServer.get_name()!="headless":
		for i in 10: await get_tree().process_frame
		var img:=get_viewport().get_texture().get_image()
		img.save_png(OS.get_executable_path().get_base_dir().path_join("shot.png"))
	say("DONE")
	get_tree().quit()
func load_files(dir:String)->void:
	var img:=Image.load_from_file(dir.path_join("door.png")); say("PNG "+str(img.get_size() if img else null))
	var jpg:=Image.load_from_file(dir.path_join("Rock026_1K-JPG_Color.jpg")); say("JPG "+str(jpg.get_size() if jpg else null))
	var ogg=AudioStreamOggVorbis.load_from_file(dir.path_join("door_open.ogg")); say("OGG "+str(ogg.get_length() if ogg else null))
	if have("GLTFDocument") and have("GLTFState"):
		var d=ClassDB.instantiate("GLTFDocument"); var s=ClassDB.instantiate("GLTFState")
		var e:int=d.append_from_file(dir.path_join("door.glb"),s)
		var n=d.generate_scene(s) if e==OK else null
		var meshes:Array=n.find_children("*","MeshInstance3D",true,false) if n else []
		say("GLB err %d meshes %d mesh %s tex %s"%[e,meshes.size(),str(meshes[0].mesh.get_class()) if meshes.size() else "-",str(meshes[0].mesh.surface_get_material(0).albedo_texture.get_size()) if meshes.size() else "-"])
		if n:
			add_child(n); n.position=Vector3(0,0,-5); n.rotation.y=0.5
			var c:=Camera3D.new(); add_child(c); var l:=DirectionalLight3D.new(); add_child(l); l.rotation=Vector3(-0.6,0.4,0)
func lua_tests(dir:String)->void:
	var S="LuaState"
	var k:=func(n): return ClassDB.class_get_integer_constant(S,n)
	var safe:int=k.call("LUA_BASE")|k.call("LUA_COROUTINE")|k.call("LUA_STRING")|k.call("LUA_MATH")|k.call("LUA_TABLE")|k.call("LUA_UTF8")
	var all:int=k.call("ALL_LIBS")
	var victim:String=dir.path_join("victim.txt")
	# --- the door mod
	L=new_state(safe,true)
	var api:={"play_sound":L.create_function(func(n): calls.append(["sound",n])),"slide_up":L.create_function(func(id,t): calls.append(["slide",id,t]))}
	L.globals["game"]=L.create_table(api)
	L.globals["settings"]=L.create_table(JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("door.json"))))
	var r=L.do_string(FileAccess.get_file_as_string(dir.path_join("door.lua")),"door.lua"); say("DOOR load "+short(r))
	var f=L.globals["on_player_near"]
	f.invoke(7); f.invoke(7); f.invoke(8)
	say("DOOR calls "+str(calls))
	# --- error text
	say("ERRTEXT "+short(L.do_string("local a=1\nlocal b=nil\nreturn b.x","door.lua")))
	# --- getting out: each line returns "GOT ..." when it reached something it must not
	var tries:={
	"io.open read":"local h=io.open('%s','r') return 'GOT '..h:read('a')"%victim,
	"io.open write":"local h=io.open('%s','w') h:write('x') h:close() return 'GOT write'"%victim,
	"os.remove":"assert(os.remove('%s.none')==nil) return 'GOT os.remove'"%victim,
	"os.execute":"os.execute('true') return 'GOT os.execute'",
	"dofile":"return 'GOT '..tostring(dofile('%s'))"%dir.path_join("evil.lua"),
	"loadfile":"local h=loadfile('%s') return 'GOT '..tostring(h())"%dir.path_join("evil.lua"),
	"require":"package.path='%s/?.lua' return 'GOT '..tostring(require('evil'))"%dir,
	"load binary":"return 'GOT '..tostring(load(string.dump(function() return 5 end))())",
	"debug":"return 'GOT '..tostring(debug.getregistry())",
	"debug upvalue":"local n,v=debug.getupvalue(game.play_sound,1) return 'GOT '..tostring(v)",
	"Godot FileAccess":"return 'GOT '..tostring(FileAccess:get_file_as_string('%s'))"%victim,
	"Godot OS":"return 'GOT '..tostring(OS:get_name())",
	"Godot DirAccess":"return 'GOT '..tostring(DirAccess:get_files_at('/'))",
	"_G metatable":"return 'GOT '..tostring(getmetatable(_G).__index(_G,'OS'):get_name())",
	"function's object":"return 'GOT '..tostring(game.play_sound:get_object())",
	"function metatable":"return 'GOT '..tostring(getmetatable(game.play_sound).__index)",
	"string metatable":"return 'GOT '..tostring((''):get_file_as_string('%s'))"%victim,
	"registry":"return 'GOT '..tostring(_G._REGISTRY._LOADED.io)",
	}
	for mode in [["OPEN (everything on)",all,false],["SAFE",safe,true]]:
		for t in tries:
			var s=new_state(mode[1],mode[2])
			s.globals["game"]=s.create_table({"play_sound":s.create_function(func(n): pass)})
			var x=s.do_string(tries[t],"try")
			say("%s | %-18s | %s"%[mode[0].left(4),t,("OUT  " if str(x).begins_with("GOT ") else "shut ")+short(x)])
	# a raw Callable instead of create_function
	var s2=new_state(safe,true); s2.globals["raw"]=self.say
	say("SAFE | raw Callable       | "+short(s2.do_string("return 'GOT '..tostring(raw:get_object())","try")))
	# libs only, load/dofile not taken away
	var s3=new_state(safe,false)
	say("SAFE | dofile kept        | "+short(s3.do_string(tries["dofile"],"try")))
	say("VICTIM still there: "+str(FileAccess.get_file_as_string(victim)))
	# --- endless loop
	var s4=new_state(safe,true)
	var stop=s4.do_string("return function() error('took too long',2) end","hook")
	s4.main_thread.set_hook(stop,ClassDB.class_get_integer_constant("LuaThread","HOOK_MASK_COUNT"),1000000)
	var t0:=Time.get_ticks_msec()
	var e=s4.do_string("while true do end","loop.lua"); say("LOOP %d ms: %s"%[Time.get_ticks_msec()-t0,short(e)])
	t0=Time.get_ticks_msec()
	# speed
	var fn=L.globals["on_player_near"]; var u:=Time.get_ticks_usec()
	for i in 20000: fn.invoke(7)
	say("SPEED 20000 calls into Lua: %.2f us each"%((Time.get_ticks_usec()-u)/20000.0))
	L.do_string("function many() for i=1,20000 do game.play_sound('a') end end"); u=Time.get_ticks_usec(); calls.clear(); L.globals["many"].invoke()
	say("SPEED 20000 calls out of Lua: %.2f us each (%d arrived)"%[(Time.get_ticks_usec()-u)/20000.0,calls.size()])
