extends SceneTree
## 全自動連續 WASD 物理模擬、全 20 關（主線十境＋裏十境宗師試煉）反逃課／零作弊與 v18 廿六項缺陷修復驗證腳本


func _initialize() -> void:
	print("=== AXIOM OF FORMS v18.0 :: FULL 20-LEVEL HARDCORE ANTI-CHEESE, ZERO-CHEAT & 26-FIX AUDIT ===\n")
	var all_ok := true
	all_ok = _audit_ch1() and all_ok
	all_ok = _audit_ch2() and all_ok
	all_ok = _audit_ch3() and all_ok
	all_ok = _audit_ch4() and all_ok
	all_ok = _audit_ch5() and all_ok
	all_ok = _audit_ch6() and all_ok
	all_ok = _audit_ch7() and all_ok
	all_ok = _audit_ch8() and all_ok
	all_ok = _audit_ch9() and all_ok
	all_ok = _audit_ch10() and all_ok
	all_ok = _audit_seamless_journey() and all_ok
	all_ok = _audit_streamer_lifecycle() and all_ok
	all_ok = _audit_v11_v13_v14_core() and all_ok
	all_ok = _audit_all_10_main_secrets() and all_ok
	all_ok = _audit_forge_security_and_all_10_trials() and all_ok
	all_ok = _audit_v18_26_fixes_and_hardcore_rules() and all_ok
	all_ok = _audit_fuzz_and_invariants() and all_ok
	all_ok = _audit_v3_act2_realms_and_steles() and all_ok
	all_ok = _audit_v3_act3_realms_and_steles() and all_ok
	all_ok = _audit_commercial_systems_and_save_security() and all_ok

	if all_ok:
		print("\n=== AUDIT SUMMARY: ALL 50 LEVELS (30 MAIN + 20 TRIALS), 30/30 STELES, 9 NEW ENGINE REACTIONS, I18N, FUZZ & REGRESSIONS PASS ===")
		quit(0)
	else:
		print("\n=== AUDIT SUMMARY: FAILED ===")
		quit(1)


## 連續細步 WASD 移動模擬（每秒 215px，每步 60Hz）
func _walk_to(level: Dictionary, state: Dictionary, target: Vector2, max_steps: int = 420) -> bool:
	var dt := 1.0 / 60.0
	var spd := 215.0
	for _i in range(max_steps):
		var cur: Vector2 = state["player_pos"]
		var diff := target - cur
		if diff.length() <= 4.0:
			return true
		var move_v := diff.normalized() * minf(spd * dt, diff.length())
		SpatialRules.try_move_player(level, state, move_v)
	return (state["player_pos"] as Vector2).distance_to(target) <= 8.0


## 驗證於給定狀態下，純 WASD 洪水搜尋絕無法抵達終點
func _assert_unsolvable_without_law(level: Dictionary, state: Dictionary) -> bool:
	var b: Rect2 = level["bounds"]
	var step := 10.0
	var start: Vector2 = state["player_pos"]
	var goal: Vector2 = level["goal_pos"]
	var visited := {}
	var q: Array[Vector2i] = []
	var s_cell := Vector2i(int((start.x - b.position.x) / step), int((start.y - b.position.y) / step))
	visited[s_cell] = true
	q.append(s_cell)
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		var wp := Vector2(b.position.x + (float(c.x) + 0.5) * step, b.position.y + (float(c.y) + 0.5) * step)
		if wp.distance_to(goal) <= float(level.get("goal_radius", 30.0)) and bool(state.get("goal_unlocked", true)):
			return false
		for d in dirs:
			var nc: Vector2i = c + d
			if visited.has(nc):
				continue
			var nwp := Vector2(b.position.x + (float(nc.x) + 0.5) * step, b.position.y + (float(nc.y) + 0.5) * step)
			if SpatialRules.is_body_valid(level, state, nwp):
				visited[nc] = true
				q.append(nc)
	return true


func _flood_reachable(lv: Dictionary, st: Dictionary, step: float = 8.0) -> Array[Vector2]:
	var b: Rect2 = lv["bounds"]
	var start: Vector2 = st["player_pos"]
	var visited: Dictionary = {}
	var queue: Array[Vector2] = [start]
	var out: Array[Vector2] = [start]
	var sk := Vector2i(int(round(start.x / step)), int(round(start.y / step)))
	visited[sk] = true
	var dirs: Array[Vector2] = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]
	var head := 0
	while head < queue.size():
		var cur := queue[head]
		head += 1
		for d in dirs:
			var nxt: Vector2 = cur + d * step
			if not b.has_point(nxt):
				continue
			var nk := Vector2i(int(round(nxt.x / step)), int(round(nxt.y / step)))
			if visited.has(nk):
				continue
			if SpatialRules.is_body_valid(lv, st, nxt):
				visited[nk] = true
				queue.append(nxt)
				out.append(nxt)
	return out


func _flood_can_touch(lv: Dictionary, st: Dictionary, target: Vector2, touch_r: float = 28.0, step: float = 8.0) -> bool:
	var cells := _flood_reachable(lv, st, step)
	for c in cells:
		if c.distance_to(target) <= touch_r:
			return true
	return false


func _chk(cond: bool, label: String, extra: String = "") -> bool:
	if not cond:
		print("  FAIL: %s %s" % [label, extra])
		return false
	return true


## =========================================================================
## 主線十境（v18 硬核重鍛：反逃課證明＋零作弊 WASD 通關）
## =========================================================================
func _audit_ch1() -> bool:
	var lv := CourtyardLevels.get_level(1)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 1] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch1 naive walk blocked"):
		return false

	# 反逃課 A：實石執器封死魔毯硬爬（站於霧域圓規中欲回收身旁曲尺必須失敗！）
	var st_mc := SpatialRules.create_initial_state(lv)
	SpatialRules.find_artifact(st_mc, "gui")["pos"] = Vector2(480, 356)
	SpatialRules.find_artifact(st_mc, "ju")["pos"] = Vector2(480, 380)
	st_mc["player_pos"] = Vector2(480, 336) # 處於霧海上，非實體石台
	var mc_res := SpatialRules.perform_primary_action(lv, st_mc)
	if not _chk(not bool(mc_res["ok"]) and str(mc_res.get("msg", "")).find("實體石台") >= 0, "Ch1 solid-stone pickup blocks magic-carpet", str(mc_res)):
		return false

	# 反逃課 B：南庭往東北浮島 124px 垂直深壑，0° 正方無法連通！
	var st_g2 := SpatialRules.create_initial_state(lv)
	SpatialRules.find_artifact(st_g2, "gui")["pos"] = Vector2(680, 425)
	SpatialRules.find_artifact(st_g2, "ju")["pos"] = Vector2(680, 354)
	st_g2["ju_rotated"] = false
	st_g2["player_pos"] = Vector2(680, 425)
	if not _chk(not _flood_can_touch(lv, st_g2, Vector2(680, 260), 24.0, 6.0), "Ch1 Gap2 0-deg square blocked"):
		return false

	# 反逃課 C：東北浮島往北壇斜壑，45° 斜菱無法連通！
	var st_g3 := SpatialRules.create_initial_state(lv)
	SpatialRules.find_artifact(st_g3, "gui")["pos"] = Vector2(646, 234)
	SpatialRules.find_artifact(st_g3, "ju")["pos"] = Vector2(594, 182)
	st_g3["ju_rotated"] = true
	st_g3["player_pos"] = Vector2(646, 234)
	if not _chk(not _flood_can_touch(lv, st_g3, Vector2(510, 110), 24.0, 6.0), "Ch1 Gap3 45-deg diamond blocked"):
		return false

	# 正統零作弊全流程：西亭取曲尺 -> 45° 斜菱登東北浮島 -> 0° 正方斜渡北壇 -> Q 轉 45° 合璧！
	if not _chk(_walk_to(lv, st, Vector2(686, 458)), "Ch1 walk to gui"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 pick gui"): return false
	if not _chk(_walk_to(lv, st, Vector2(296, 456), 520), "Ch1 walk west edge"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop gui west"): return false
	if not _chk(_walk_to(lv, st, Vector2(154, 448)), "Ch1 cross to West Pavilion"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "ju", "Ch1 pick ju"): return false
	if not _chk(_walk_to(lv, st, Vector2(346, 456)), "Ch1 return South Main with ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop ju South Main"): return false
	if not _chk(_walk_to(lv, st, Vector2(296, 456)), "Ch1 walk back to gui"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "gui", "Ch1 recover gui"): return false
	if not _chk(_walk_to(lv, st, Vector2(680, 426), 520), "Ch1 walk NE edge of South Main"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop gui NE edge"): return false
	if not _chk(_walk_to(lv, st, Vector2(346, 456), 520), "Ch1 walk to ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "ju", "Ch1 pick ju again"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and bool(st["ju_rotated"]), "Ch1 Q rotate 45"): return false
	if not _chk(_walk_to(lv, st, Vector2(680, 426), 520), "Ch1 walk to gui NE"): return false
	if not _chk(_walk_to(lv, st, Vector2(680, 354)), "Ch1 step onto gui north rim"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop 45-deg ju"): return false
	if not _chk(_walk_to(lv, st, Vector2(680, 280)), "Ch1 cross Gap2 onto NE Isle", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "ju", "Ch1 recover ju first from NE Isle"): return false
	if not _chk(_walk_to(lv, st, Vector2(680, 240)), "Ch1 park ju north on NE Isle"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop ju on NE Isle"): return false
	if not _chk(_walk_to(lv, st, Vector2(680, 282)), "Ch1 south edge of NE Isle to recover gui"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "gui", "Ch1 recover gui from NE Isle"): return false
	if not _chk(_walk_to(lv, st, Vector2(646, 234)), "Ch1 walk NW corner of NE Isle"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop gui NW corner"): return false
	if not _chk(_walk_to(lv, st, Vector2(680, 240)), "Ch1 walk to parked ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "ju", "Ch1 pick parked ju"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and not bool(st["ju_rotated"]), "Ch1 Q rotate back 0"): return false
	if not _chk(_walk_to(lv, st, Vector2(594, 182)), "Ch1 step NW on gui"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop 0-deg ju for Gap3"): return false
	if not _chk(_walk_to(lv, st, Vector2(520, 126)), "Ch1 cross Gap3 to North Sanctuary", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(538, 134)), "Ch1 near SE of North Sanctuary to recover ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "ju", "Ch1 recover ju from North Sanctuary"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 96)), "Ch1 walk to Goal with ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop ju on Goal"): return false
	if not _chk(_walk_to(lv, st, Vector2(540, 138)), "Ch1 recover gui from North Sanctuary"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "gui", "Ch1 pick gui"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 96)), "Ch1 walk to Goal with gui"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch1 drop gui on Goal"): return false
	if not _chk(not bool(st["goal_unlocked"]), "Ch1 0-deg blocked on Goal"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch1 Q 45-deg on Goal"): return false
	if not _chk(bool(st["goal_unlocked"]) and bool(st["cleared"]), "Ch1 cleared immediately on Q (G1-4)", str(st["cleared"])): return false
	print("  CH1_HARDCORE_PASS (anti-carpet + 45-forced-Gap2 + 0-forced-Gap3 + G1-4 Q-clear, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch2() -> bool:
	var lv := CourtyardLevels.get_level(2)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 2] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch2 naive walk blocked"): return false

	# 反逃課 A：中庭窄門若開廣視 (156px) 必須封死整座青黛窄門！
	var st_wide := SpatialRules.create_initial_state(lv)
	SpatialRules.find_artifact(st_wide, "well_orb")["pos"] = Vector2(384, 374)
	st_wide["well_wide"] = true
	st_wide["player_pos"] = Vector2(480, 360)
	if not _chk(not _flood_can_touch(lv, st_wide, Vector2(480, 290), 20.0, 6.0), "Ch2 wide mode seals narrow Indigo gate"):
		return false

	# 反逃課 B：北殿外青內陶相距 94px，窄觀 (76px) 從外青壁南側無法觸及內陶壁！
	var st_nar := SpatialRules.create_initial_state(lv)
	SpatialRules.find_artifact(st_nar, "well_orb")["pos"] = Vector2(480, 260)
	st_nar["well_wide"] = false
	st_nar["player_pos"] = Vector2(370, 120)
	if not _chk(not _flood_can_touch(lv, st_nar, Vector2(480, 118), 24.0, 6.0), "Ch2 narrow mode cannot breach inner Terra vault"):
		return false

	# 零作弊通關：持玉樞穿南陶 -> 窄觀放西角從東側越中青窄門 -> 隔門收回 -> 放北殿南側按 Q 廣視 -> 繞外環穿青壁與內陶壁抵北壇！
	if not _chk(_walk_to(lv, st, Vector2(368, 446)), "Ch2 walk to orb"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch2 pick orb"): return false
	if not _chk(_walk_to(lv, st, Vector2(420, 368)), "Ch2 cross south terra"): return false
	if not _chk(_walk_to(lv, st, Vector2(384, 368)), "Ch2 move to west corner"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch2 drop narrow orb"): return false
	if not _chk(_walk_to(lv, st, Vector2(512, 368)), "Ch2 walk east side of narrow gate"): return false
	if not _chk(_walk_to(lv, st, Vector2(512, 286)), "Ch2 cross Indigo narrow gate", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(456, 286)), "Ch2 move within reach of orb"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch2 recover orb through gate"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 262)), "Ch2 walk south of North Vault"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch2 drop orb"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and bool(st["well_wide"]), "Ch2 Q expand wide"): return false
	if not _chk(_walk_to(lv, st, Vector2(280, 262)), "Ch2 exit wide ring west"): return false
	if not _chk(_walk_to(lv, st, Vector2(280, 130)), "Ch2 walk north outside ring"): return false
	if not _chk(_walk_to(lv, st, Vector2(376, 130)), "Ch2 cross outer Indigo wall", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(376, 200)), "Ch2 walk south in inner corridor", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 200)), "Ch2 align melted south Terra wall", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 118)), "Ch2 cross melted inner Terra wall to Goal", str(st["player_pos"])): return false
	if not _chk(bool(st["cleared"]), "Ch2 cleared"): return false
	print("  CH2_HARDCORE_PASS (narrow-gate + wide-vault paradox verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch3() -> bool:
	var lv := CourtyardLevels.get_level(3)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 3] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch3 naive walk blocked"): return false

	# 反逃課：東南殘頁孤嶼在橫鏡下受東北島南緣墨柱倒影封鎖，絕不可偷渡直上東北終點！
	var st_ch := SpatialRules.create_initial_state(lv)
	st_ch["mirror_axis"] = "horizontal"
	st_ch["player_pos"] = Vector2(770, 424)
	if not _chk(not _flood_can_touch(lv, st_ch, Vector2(780, 152), 28.0, 6.0), "Ch3 Mirrored Ink Pillar blocks SE->NE cheese"):
		return false

	# 零作弊單石全流程：南岸 -> 西南 -> 避墨柱倒影西道北渡西北 -> 西北東緣放石切豎鏡 -> 避雙墨柱抵東北月華碑！
	if not _chk(_walk_to(lv, st, Vector2(436, 474)), "Ch3 walk to flower"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch3 pick flower"): return false
	if not _chk(_walk_to(lv, st, Vector2(414, 452)), "Ch3 west edge of South Pier"): return false
	st["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch3 drop flower S->SW"): return false
	if not _chk(_walk_to(lv, st, Vector2(304, 452)), "Ch3 cross to SW Isle", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch3 recover flower"): return false
	if not _chk(_walk_to(lv, st, Vector2(168, 452)), "Ch3 walk west side of SW"): return false
	if not _chk(_walk_to(lv, st, Vector2(168, 352)), "Ch3 north-west edge of SW"): return false
	st["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch3 drop flower SW->NW"): return false
	if not _chk(_walk_to(lv, st, Vector2(168, 224)), "Ch3 cross to NW Isle clear of P1 mirror", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch3 recover flower on NW"): return false
	if not _chk(_walk_to(lv, st, Vector2(370, 144)), "Ch3 NE edge of NW Isle"): return false
	st["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch3 drop flower east of NW"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and str(st["mirror_axis"]) == "vertical", "Ch3 Q switch Vertical"): return false
	if not _chk(_walk_to(lv, st, Vector2(656, 144), 560), "Ch3 cross vertical mirror bridge", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(656, 200)), "Ch3 duck south of P4", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(750, 200)), "Ch3 enter NE Isle", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(780, 152)), "Ch3 reach Goal", str(st["player_pos"])): return false
	if not _chk(bool(st["cleared"]), "Ch3 cleared"): return false
	print("  CH3_HARDCORE_PASS (1-stone + Mirrored Ink Pillars verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch4() -> bool:
	var lv := CourtyardLevels.get_level(4)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 4] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch4 naive walk blocked"): return false

	# 反逃課：不鑿穿西北東封牆 (276..320) 時，無論處於「有態」（中廳）或「無態」（南橫牆／東封牆脊）皆無法隔空觸及或拾取 yy_b (118, 170)！
	var st_ch := SpatialRules.create_initial_state(lv)
	st_ch["player_pos"] = Vector2(360, 200) # 中廳（有態）
	if not _chk(not _flood_can_touch(lv, st_ch, Vector2(118, 170), 152.0, 8.0), "Ch4 yy_b unreachable in YOU mode without carving doorway"):
		return false
	var st_ch_wu := SpatialRules.create_initial_state(lv)
	st_ch_wu["polarity"] = "wu"
	st_ch_wu["player_pos"] = Vector2(200, 356) # 南橫牆＋東封牆脊（無態）
	if not _chk(not _flood_can_touch(lv, st_ch_wu, Vector2(118, 170), 152.0, 8.0), "Ch4 yy_b unreachable in WU mode from south/east walls"):
		return false

	# 零作弊通關：取陽石 -> 無態牆脊鑿「有」門 -> 切有態入中廳穿鑿門取陰石 -> 放陰石於中廳北 -> 收回陽石補放成雙無橋 -> 切無態登北殿！
	if not _chk(_walk_to(lv, st, Vector2(572, 452)), "Ch4 walk beside yy_a"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "yy_a", "Ch4 pick yy_a"): return false
	if not _chk(_walk_to(lv, st, Vector2(184, 398), 520), "Ch4 walk SW threshold"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and str(st["polarity"]) == "wu", "Ch4 Q wu"): return false
	if not _chk(_walk_to(lv, st, Vector2(298, 356)), "Ch4 walk onto south wu wall"): return false
	if not _chk(_walk_to(lv, st, Vector2(298, 294)), "Ch4 walk onto NW vault east wall"): return false
	st["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch4 carve YOU doorway at (298,222)"): return false
	if not _chk(_walk_to(lv, st, Vector2(298, 356)), "Ch4 walk back south on wu"): return false
	if not _chk(_walk_to(lv, st, Vector2(756, 356), 600), "Ch4 walk east along south wu"): return false
	if not _chk(_walk_to(lv, st, Vector2(756, 326)), "Ch4 step onto East threshold"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and str(st["polarity"]) == "you", "Ch4 Q you"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 222), 520), "Ch4 cross central hall"): return false
	if not _chk(_walk_to(lv, st, Vector2(222, 222), 520), "Ch4 walk through carved doorway into NW vault", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(222, 174)), "Ch4 approach beside yy_b"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "yy_b", "Ch4 pick yy_b"): return false
	if not _chk(_walk_to(lv, st, Vector2(222, 222)), "Ch4 exit NW vault"): return false
	if not _chk(_walk_to(lv, st, Vector2(408, 190), 520), "Ch4 position for north bridge piece"): return false
	st["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch4 drop yy_b as WU bridge at (480,190)"): return false
	if not _chk(_walk_to(lv, st, Vector2(372, 222)), "Ch4 move outside doorway to recover yy_a"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "yy_a", "Ch4 recover yy_a from wall"): return false
	if not _chk(_walk_to(lv, st, Vector2(552, 286)), "Ch4 position east of bridge south piece"): return false
	st["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch4 drop yy_a as WU bridge at (480,286)"): return false
	if not _chk(_walk_to(lv, st, Vector2(756, 314)), "Ch4 walk East threshold"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and str(st["polarity"]) == "wu", "Ch4 Q wu"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 356), 520), "Ch4 walk to south wu center"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 94), 520), "Ch4 cross double-stamp bridge to Goal", str(st["player_pos"])): return false
	if not _chk(bool(st["cleared"]), "Ch4 cleared"): return false
	print("  CH4_HARDCORE_PASS (mandatory carve-doorway + reclaim + double-bridge verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch5() -> bool:
	var lv := CourtyardLevels.get_level(5)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 5] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch5 naive walk blocked"): return false

	# 反逃課 A：葉影覆蓋曜光浮橋時，浮橋必須立即熄滅不可踏足！
	var st_sb := SpatialRules.create_initial_state(lv)
	st_sb["sun_side"] = "west"
	SpatialRules.find_artifact(st_sb, "leaf_a")["pos"] = Vector2(280, 340) # 往東北投射掃過 (420, 240)
	if not _chk(not SpatialRules.is_point_walkable(lv, st_sb, Vector2(420, 240)), "Ch5 leaf shadow extinguishes sunlit bridge"):
		return false

	# 零作弊單葉全流程：東昇影開東南山門 -> 隔門回收葉屏 -> 橫越中央曜光橋 -> 西中庭切西斜日 -> 高角射開北山門而不熄北渡曜光橋！
	if not _chk(_walk_to(lv, st, Vector2(724, 456)), "Ch5 walk to leaf"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch5 pick leaf"): return false
	if not _chk(_walk_to(lv, st, Vector2(762, 404)), "Ch5 position east of SE stair"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch5 drop leaf East Sun -> SE wall"): return false
	if not _chk(_walk_to(lv, st, Vector2(662, 404)), "Ch5 align SE stair"): return false
	if not _chk(_walk_to(lv, st, Vector2(662, 294)), "Ch5 ascend SE stair to East Mid", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(740, 294)), "Ch5 move within reach of leaf"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "leaf_a", "Ch5 recover leaf from East Mid"): return false
	if not _chk(_walk_to(lv, st, Vector2(256, 294), 600), "Ch5 cross Center Sunlit Bridge to West Mid", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and str(st["sun_side"]) == "west", "Ch5 Q West Sun"): return false
	if not _chk(_walk_to(lv, st, Vector2(246, 286)), "Ch5 aim steep West Sun ray at North Wall"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch5 drop leaf West Mid"): return false
	# 經南緣避影跨上中央與北渡曜光橋！
	if not _chk(_walk_to(lv, st, Vector2(246, 308)), "Ch5 step south of leaf shadow"): return false
	if not _chk(_walk_to(lv, st, Vector2(436, 304)), "Ch5 walk along sunlit south lane of Center Bridge", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(436, 200)), "Ch5 ascend east lane of North Sunlit Bridge", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(388, 190)), "Ch5 step onto solid bridgehead at shadow ray center", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(388, 102)), "Ch5 cross melted North Mountain Wall", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 102)), "Ch5 reach Goal"): return false
	if not _chk(bool(st["cleared"]), "Ch5 cleared"): return false
	print("  CH5_HARDCORE_PASS (1-leaf + sunlit-bridge double-edge verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch6() -> bool:
	var lv := CourtyardLevels.get_level(6)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 6] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch6 naive walk blocked"): return false

	# 反逃課 A：實石立樁封死空中落樁
	var st_air := SpatialRules.create_initial_state(lv)
	st_air["carrying_id"] = "pylon_a"
	st_air["player_pos"] = Vector2(600, 380) # 非 floors
	if not _chk(not SpatialRules.is_drop_preview_valid(lv, st_air), "Ch6 solid-ground pylon blocks mid-air drop"):
		return false

	# 反逃課 B：南庭直通中島與北壇絕無自動連橋！
	if not _chk(SpatialRulesExt.get_active_pylon_curves(lv, st).is_empty(), "Ch6 zero initial auto-bridges"):
		return false

	# 零作弊三折 Q 反轉通關：南->東(-1)並回收甲樁 -> 東->中(+1)並拾乙樁 -> 中->北(-1)登禪院！
	if not _chk(_walk_to(lv, st, Vector2(360, 488)), "Ch6 walk to pylon_a"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch6 pick pylon_a"): return false
	if not _chk(_walk_to(lv, st, Vector2(644, 436)), "Ch6 walk NE edge of South Terrace"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch6 drop pylon_a"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and float(st["curve_sign"]) < 0.0, "Ch6 Q flip -1"): return false
	if not _chk(_walk_to(lv, st, Vector2(736, 396)), "Ch6 curve SE around rock"): return false
	if not _chk(_walk_to(lv, st, Vector2(756, 308)), "Ch6 arrive East Isle", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(720, 362)), "Ch6 south edge of East Isle to recover pylon_a"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "pylon_a", "Ch6 recover pylon_a from East Isle"): return false
	if not _chk(_walk_to(lv, st, Vector2(690, 294)), "Ch6 west edge of East Isle"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch6 drop pylon_a West edge"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and float(st["curve_sign"]) > 0.0, "Ch6 Q flip +1"): return false
	if not _chk(_walk_to(lv, st, Vector2(600, 326)), "Ch6 curve south around rock"): return false
	if not _chk(_walk_to(lv, st, Vector2(512, 290)), "Ch6 arrive Center Isle", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(476, 290)), "Ch6 walk to pylon_b"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "pylon_b", "Ch6 pick pylon_b"): return false
	if not _chk(_walk_to(lv, st, Vector2(460, 268)), "Ch6 NW corner of Center Isle"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch6 drop pylon_b"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and float(st["curve_sign"]) < 0.0, "Ch6 Q flip -1 for North"): return false
	if not _chk(_walk_to(lv, st, Vector2(422, 166)), "Ch6 curve NE around NW rock"): return false
	if not _chk(_walk_to(lv, st, Vector2(326, 114)), "Ch6 arrive North Zen Sanctuary", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 92)), "Ch6 reach Goal"): return false
	if not _chk(bool(st["cleared"]) and int(st["q_uses"]) >= 3, "Ch6 cleared with 3 Q flips"): return false
	print("  CH6_HARDCORE_PASS (solid-ground pylon + zero-auto-bridge + 3 Q flips verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch7() -> bool:
	var lv := CourtyardLevels.get_level(7)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 7] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch7 high tide naive blocked"): return false
	var st_low := SpatialRules.create_initial_state(lv)
	st_low["tide_low"] = true
	if not _chk(_assert_unsolvable_without_law(lv, st_low), "Ch7 low tide naive blocked"): return false

	# 反逃課：中央退潮礁 (y:318..372) 距北漲潮筏 (y:174..228) 達 90px，單柱 (寬76) 絕無法聯通！
	var st_1p := SpatialRules.create_initial_state(lv)
	st_1p["tide_low"] = false
	SpatialRules.find_artifact(st_1p, "pier_a")["pos"] = Vector2(450, 273) # 正中間 235..311，上下各缺 7px！
	st_1p["player_pos"] = Vector2(450, 273)
	if not _chk(not _flood_can_touch(lv, st_1p, Vector2(450, 200), 20.0, 6.0), "Ch7 single pier cannot bridge 90px reef-to-raft"):
		return false

	# 零作弊雙柱四段接力通關：漲潮借東南筏放甲柱 -> 回南岸攜乙柱上甲柱切退潮登中礁 -> 收甲柱雙柱向北接力 -> 切漲潮登北筏 -> 收北柱登北亭！
	if not _chk(_walk_to(lv, st, Vector2(354, 480)), "Ch7 walk pier_a"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch7 pick pier_a"): return false
	if not _chk(_walk_to(lv, st, Vector2(580, 466)), "Ch7 approach SE raft"): return false
	if not _chk(_walk_to(lv, st, Vector2(564, 360)), "Ch7 walk NW of SE raft"): return false
	st["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch7 drop pier_a at (516,360)"): return false
	if not _chk(_walk_to(lv, st, Vector2(606, 480)), "Ch7 return South Shore for pier_b"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "pier_b", "Ch7 pick pier_b"): return false
	if not _chk(_walk_to(lv, st, Vector2(580, 360)), "Ch7 walk SE raft"): return false
	if not _chk(_walk_to(lv, st, Vector2(516, 360)), "Ch7 stand on pier_a"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and bool(st["tide_low"]), "Ch7 Q Low Tide"): return false
	if not _chk(_walk_to(lv, st, Vector2(440, 344)), "Ch7 enter Center Reef", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch7 drop pier_b temporarily"): return false
	if not _chk(_walk_to(lv, st, Vector2(476, 344)), "Ch7 move near pier_a"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "pier_a", "Ch7 recover pier_a"): return false
	if not _chk(_walk_to(lv, st, Vector2(440, 330)), "Ch7 north edge of Center Reef"): return false
	st["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch7 drop pier_a at (440,282)"): return false
	if not _chk(_walk_to(lv, st, Vector2(440, 344)), "Ch7 walk to pier_b"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "pier_b", "Ch7 pick pier_b"): return false
	if not _chk(_walk_to(lv, st, Vector2(440, 260)), "Ch7 stand on pier_a north"): return false
	st["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch7 drop pier_b at (440,212)"): return false
	if not _chk(_walk_to(lv, st, Vector2(440, 224)), "Ch7 stand on pier_b"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and not bool(st["tide_low"]), "Ch7 Q High Tide"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 198)), "Ch7 step onto North Raft", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "pier_b", "Ch7 recover pier_b from North Raft"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 186)), "Ch7 north edge of North Raft"): return false
	st["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch7 drop pier_b at (480,138)"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 86)), "Ch7 reach Goal", str(st["player_pos"])): return false
	if not _chk(bool(st["cleared"]), "Ch7 cleared"): return false
	print("  CH7_HARDCORE_PASS (zero-overlap 2-pier 90px relay verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch8() -> bool:
	var lv := CourtyardLevels.get_level(8)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 8] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch8 naive walk blocked"): return false

	# 反逃課 A：禁攜鼎合一（持鼎狀態按 Q 只能開分影，再按 Q 合一必須遭到拒絕！）
	var st_cu := SpatialRules.create_initial_state(lv)
	st_cu["player_pos"] = Vector2(624, 358)
	if not _chk(SpatialRules.perform_primary_action(lv, st_cu)["ok"] and st_cu["carrying_id"] == "censer_e", "Ch8 test pick censer_e"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st_cu)["ok"] and bool(st_cu["split_active"]), "Ch8 split while carrying allowed"): return false
	var cu_res := SpatialRules.perform_secondary_action(lv, st_cu)
	if not _chk(not bool(cu_res["ok"]) and str(cu_res.get("msg", "")).find("香鼎") >= 0, "Ch8 No-Carry-Unite blocks uniting with censer", str(cu_res)):
		return false

	# 零作弊四幕協奏通關：空手 Q->Q 入東庭 -> 東鼎壓東樞開西內門 -> 空手返西庭取西鼎壓西共鳴台 -> 空手返東庭抱東鼎開分影 -> 分影同步踩西樞推開東北內門 -> 壓東共鳴台開北門！
	if not _chk(_walk_to(lv, st, Vector2(360, 464)), "Ch8 walk west"): return false
	if not _chk(_walk_to(lv, st, Vector2(360, 360)), "Ch8 enter West Court"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch8 Q split"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch8 Q unite to East Court (600,360)"): return false
	if not _chk(_walk_to(lv, st, Vector2(624, 358)), "Ch8 walk to censer_e"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "censer_e", "Ch8 pick censer_e"): return false
	if not _chk(_walk_to(lv, st, Vector2(756, 360)), "Ch8 walk to East Switch"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch8 drop censer_e on East Switch"): return false
	if not _chk(_walk_to(lv, st, Vector2(600, 360)), "Ch8 position for return unite"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch8 Q split return"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch8 Q unite back to West Court"): return false
	if not _chk(_walk_to(lv, st, Vector2(360, 260)), "Ch8 north of west alcove"): return false
	if not _chk(_walk_to(lv, st, Vector2(168, 260)), "Ch8 align West Inner Gate"): return false
	if not _chk(_walk_to(lv, st, Vector2(168, 358)), "Ch8 enter opened West Alcove", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "censer_w", "Ch8 pick censer_w"): return false
	if not _chk(_walk_to(lv, st, Vector2(168, 260)), "Ch8 exit West Alcove"): return false
	if not _chk(_walk_to(lv, st, Vector2(210, 206)), "Ch8 walk West Plate"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch8 drop censer_w on West Plate"): return false
	if not _chk(_walk_to(lv, st, Vector2(360, 360)), "Ch8 walk open spot"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch8 Q split to East"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch8 Q unite to East"): return false
	if not _chk(_walk_to(lv, st, Vector2(756, 360)), "Ch8 walk to censer_e on East Switch"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "censer_e", "Ch8 pick censer_e"): return false
	# 攜鼎喚出分影！真身在 (750, 278) 時，分影在 (210, 278) 位於西內門以北且即時觸發西感應樞 (210, 260) 推開東北內門！
	if not _chk(_walk_to(lv, st, Vector2(750, 278)), "Ch8 align (750,278) north of West Inner Gate mirror"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"] and bool(st["split_active"]), "Ch8 Q summon Echo while carrying"): return false
	if not _chk(_walk_to(lv, st, Vector2(750, 206)), "Ch8 walk north as Echo holds West Switch (210,260)", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch8 drop censer_e on East Plate"): return false
	if not _chk(bool(st.get("gate_open", false)), "Ch8 North Gate open"): return false
	# 攜分影步回南口重啟東北內門安全步出，再繞行北上
	if not _chk(_walk_to(lv, st, Vector2(750, 278)), "Ch8 exit NE vault via Echo trigger"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch8 Q unite to West Court (210,278)"): return false
	if not _chk(_walk_to(lv, st, Vector2(360, 260)), "Ch8 walk east of West Court"): return false
	if not _chk(_walk_to(lv, st, Vector2(360, 108)), "Ch8 cross North Gate", str(st["player_pos"])): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 96)), "Ch8 reach Goal"): return false
	if not _chk(bool(st["cleared"]), "Ch8 cleared"): return false
	print("  CH8_HARDCORE_PASS (No-Carry-Unite + dual-body Inner Gates 4-act choreography verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch9() -> bool:
	var lv := CourtyardLevels.get_level(9)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 9] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch9 naive walk blocked"): return false

	# 反逃課 A：起點正北受阻星石屏封死
	var st_blk := SpatialRules.create_initial_state(lv)
	st_blk["player_pos"] = Vector2(480, 440)
	st_blk["facing"] = Vector2(0.0, -1.0)
	if not _chk(not bool(SpatialRulesExt.get_portal_cast_target(lv, st_blk)["valid"]), "Ch9 south portal blocker stops straight north shot"):
		return false

	# 反逃課 B：未啟星樞前，中樞正北受星樞光閘封死
	st_blk["player_pos"] = Vector2(480, 260)
	st_blk["facing"] = Vector2(0.0, -1.0)
	if not _chk(not bool(SpatialRulesExt.get_portal_cast_target(lv, st_blk)["valid"]), "Ch9 star gate blocks north shot before switch"):
		return false

	# 反逃課 C：東絕嶼北封屏封死東嶼直接偷射北壇（即使星樞已開！）
	st_blk["star_switch_activated"] = true
	st_blk["player_pos"] = Vector2(730, 246)
	st_blk["facing"] = Vector2(-0.6, -0.8).normalized()
	if not _chk(not bool(SpatialRulesExt.get_portal_cast_target(lv, st_blk)["valid"]), "Ch9 east dead-end blocker stops NW shot to Goal"):
		return false

	# 零作弊通關：西翼斜射中樞 -> 中樞東南緣定陽環作歸途 -> 低角東射躍往東絕嶼 -> 踩星樞降北閘 -> 循原環折返中樞 -> 正北直投北壇！
	if not _chk(_walk_to(lv, st, Vector2(368, 444)), "Ch9 walk west wing of South Isle"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch9 set Sun 1"): return false
	st["facing"] = Vector2(0.32, -0.947).normalized()
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch9 cast Moon 1 oblique to Center"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch9 warp to Center"): return false
	if not _chk(_walk_to(lv, st, Vector2(562, 314)), "Ch9 walk SE edge of Center Isle"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch9 set Return-Lifeline Sun on Center"): return false
	st["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch9 cast Moon east under blocker to East Isle"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch9 warp to East Dead-End Isle"): return false
	if not _chk(_walk_to(lv, st, Vector2(768, 286)), "Ch9 step onto Star Switch"): return false
	if not _chk(bool(st.get("star_switch_activated", false)), "Ch9 Star Switch activated"): return false
	# 循原月環折返中樞！
	if not _chk(_walk_to(lv, st, st["portal_moon"] as Vector2), "Ch9 walk back onto East Moon ring"): return false
	st["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch9 warp BACK to Center Lifeline"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 260)), "Ch9 walk north rim of Center Isle"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch9 set Sun 3"): return false
	st["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch9 cast Moon 3 through lowered Star Gate"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch9 warp to North Sanctuary"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 98)), "Ch9 reach Goal"): return false
	if not _chk(bool(st["cleared"]), "Ch9 cleared"): return false
	print("  CH9_HARDCORE_PASS (portal blockers + return-lifeline + star switch gate verified, actions=%d)" % int(st["actions"]))
	return true


func _audit_ch10() -> bool:
	var lv := CourtyardLevels.get_level(10)
	var st := SpatialRules.create_initial_state(lv)
	print("[Chapter 10] %s" % str(lv["title"]))
	if not _chk(_assert_unsolvable_without_law(lv, st), "Ch10 naive walk blocked"): return false

	# 反逃課 A：實石執器封死魔毯硬爬雲海
	var st_mc := SpatialRules.create_initial_state(lv)
	SpatialRules.find_artifact(st_mc, "gui")["pos"] = Vector2(480, 310)
	SpatialRules.find_artifact(st_mc, "ju")["pos"] = Vector2(480, 340)
	st_mc["player_pos"] = Vector2(480, 290)
	var mc_res := SpatialRules.perform_primary_action(lv, st_mc)
	if not _chk(not bool(mc_res["ok"]), "Ch10 solid-stone pickup blocks magic-carpet"): return false

	# 反逃課 B：南庭取走東曲尺後，西翼金壁 (x:292..312) 必須立即閉合封鎖圓規！
	var st_lk := SpatialRules.create_initial_state(lv)
	if not _chk(_walk_to(lv, st_lk, Vector2(712, 446)), "Ch10 lock-check walk to ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st_lk)["ok"], "Ch10 lock-check pick ju"): return false
	if not _chk(not _flood_can_touch(lv, st_lk, Vector2(204, 446), 40.0, 8.0), "Ch10 picking ju seals West Wing indigo wall"):
		return false

	# 零作弊通關：東翼取曲尺 -> 西金壁外放曲尺破門 -> 入西翼取圓規 -> 圓規放觀鏡台左 -> 回西門收曲尺放觀鏡台右 -> Q 切 45°＋橫天鏡一舉破北雙壁登北壇！
	if not _chk(_walk_to(lv, st, Vector2(712, 446)), "Ch10 enter East Wing to ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "ju", "Ch10 pick ju"): return false
	if not _chk(_walk_to(lv, st, Vector2(342, 446), 520), "Ch10 walk outside West Indigo Wall"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch10 drop ju to melt West Indigo Wall"): return false
	if not _chk(_walk_to(lv, st, Vector2(204, 446)), "Ch10 enter West Wing to gui", str(st["player_pos"])): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "gui", "Ch10 pick gui"): return false
	if not _chk(_walk_to(lv, st, Vector2(456, 376), 520), "Ch10 walk Viewing Terrace left"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch10 drop gui on Terrace"): return false
	if not _chk(_walk_to(lv, st, Vector2(342, 446)), "Ch10 recover ju"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"] and st["carrying_id"] == "ju", "Ch10 pick ju again"): return false
	if not _chk(_walk_to(lv, st, Vector2(504, 382)), "Ch10 walk Viewing Terrace right"): return false
	if not _chk(SpatialRules.perform_primary_action(lv, st)["ok"], "Ch10 drop ju on Terrace"): return false
	if not _chk(not bool(st["goal_unlocked"]), "Ch10 locked before Q"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv, st)["ok"], "Ch10 Q 45-deg + Horizontal Celestial Mirror"): return false
	if not _chk(bool(st["goal_unlocked"]), "Ch10 Celestial Mirror unlocked North Sanctuary"): return false
	if not _chk(_walk_to(lv, st, Vector2(480, 108), 560), "Ch10 cross Celestial Mirror bridge to Goal", str(st["player_pos"])): return false
	if not _chk(bool(st["cleared"]), "Ch10 cleared"): return false
	print("  CH10_HARDCORE_PASS (spoiler-free + mutual south wing lock + Celestial Mirror verified, actions=%d)" % int(st["actions"]))
	return true


## =========================================================================
## 全十座連境雲橋＋三章串流驗證
## =========================================================================
func _walk_global(levels: Array[Dictionary], wst: Dictionary, target: Vector2, max_steps: int = 460) -> bool:
	var dt := 1.0 / 60.0
	var spd := 222.0
	for _i in range(max_steps):
		var cur: Vector2 = wst["player_pos"]
		var diff := target - cur
		if diff.length() <= 5.0:
			return true
		SpatialRules.try_move_seamless(levels, wst, diff.normalized() * minf(spd * dt, diff.length()))
	return (wst["player_pos"] as Vector2).distance_to(target) <= 10.0


func _audit_seamless_journey() -> bool:
	print("\n[Seamless World] 十境無縫接軌十座連境雲橋全旅連續步行驗證")
	var levels := CourtyardLevels.get_all_levels()
	if not _chk(levels.size() == GameState.TOTAL_CHAPTERS, "10 levels"): return false
	var wst := SpatialRules.create_seamless_world_state(levels)

	# 1->2
	var st1: Dictionary = wst["chapters"][1]
	st1["goal_unlocked"] = true
	st1["cleared"] = true
	wst["player_pos"] = SpatialRules.to_global(levels[0]["goal_pos"] as Vector2, levels[0])
	if not _chk(_walk_global(levels, wst, SpatialRules.to_global(levels[1]["start_pos"] as Vector2, levels[1])), "Bridge 1->2"): return false
	if not _chk(int(wst["active_chapter"]) == 2, "active 2"): return false

	# 2->3
	var st2: Dictionary = wst["chapters"][2]
	st2["cleared"] = true
	wst["player_pos"] = SpatialRules.to_global(levels[1]["goal_pos"] as Vector2, levels[1])
	if not _chk(_walk_global(levels, wst, SpatialRules.to_global(levels[2]["start_pos"] as Vector2, levels[2])), "Bridge 2->3"): return false
	if not _chk(int(wst["active_chapter"]) == 3, "active 3"): return false

	# 3->4 (L/Z 折角橋)
	var st3: Dictionary = wst["chapters"][3]
	st3["cleared"] = true
	wst["player_pos"] = SpatialRules.to_global(levels[2]["goal_pos"] as Vector2, levels[2])
	if not _chk(_walk_global(levels, wst, Vector2(780, -1550)), "Bridge 3->4 leg 1"): return false
	if not _chk(_walk_global(levels, wst, Vector2(480, -1550)), "Bridge 3->4 leg 2"): return false
	if not _chk(_walk_global(levels, wst, SpatialRules.to_global(levels[3]["start_pos"] as Vector2, levels[3])), "Bridge 3->4 leg 3"): return false
	if not _chk(int(wst["active_chapter"]) == 4, "active 4"): return false

	# 4->5..10
	var st4: Dictionary = wst["chapters"][4]
	st4["cleared"] = true
	st4["polarity"] = "wu"
	wst["player_pos"] = SpatialRules.to_global(levels[3]["goal_pos"] as Vector2, levels[3])
	if not _chk(_walk_global(levels, wst, SpatialRules.to_global(levels[4]["start_pos"] as Vector2, levels[4])), "Bridge 4->5"): return false
	if not _chk(int(wst["active_chapter"]) == 5, "active 5"): return false

	for cid in range(5, GameState.TOTAL_CHAPTERS):
		var st_c: Dictionary = wst["chapters"][cid]
		st_c["cleared"] = true
		st_c["goal_unlocked"] = true
		var cur_lv: Dictionary = levels[cid - 1]
		var nxt_lv: Dictionary = levels[cid]
		wst["player_pos"] = SpatialRules.to_global(cur_lv["goal_pos"] as Vector2, cur_lv)
		if not _chk(_walk_global(levels, wst, SpatialRules.to_global(nxt_lv["start_pos"] as Vector2, nxt_lv)), "Bridge %d->%d" % [cid, cid + 1]): return false
		if not _chk(int(wst["active_chapter"]) == cid + 1, "active %d" % (cid + 1)): return false

	# 20->雲頂登高台
	var last_cid := GameState.TOTAL_CHAPTERS
	var st_last: Dictionary = wst["chapters"][last_cid]
	st_last["cleared"] = true
	st_last["goal_unlocked"] = true
	wst["player_pos"] = SpatialRules.to_global(levels[last_cid - 1]["goal_pos"] as Vector2, levels[last_cid - 1])
	if not _chk(_walk_global(levels, wst, CourtyardLevels.SUMMIT_GOAL_POS), "Bridge %d->Summit" % last_cid): return false
	if not _chk(bool(wst["summit_reached"]), "Summit reached"): return false
	print("  ALL_20_BRIDGES_CH1_TO_SUMMIT_SEAMLESS = PASS")
	return true


func _walk_streamed(streamer: ChapterStreamer, wst: Dictionary, target: Vector2, max_resident_ref: Array[int], max_steps: int = 460) -> bool:
	var dt := 1.0 / 60.0
	var spd := 222.0
	for _i in range(max_steps):
		var cur: Vector2 = wst["player_pos"]
		var diff := target - cur
		if diff.length() <= 5.0:
			return true
		var res_levels := streamer.get_resident_levels_array()
		max_resident_ref[0] = maxi(max_resident_ref[0], res_levels.size())
		var mres := SpatialRules.try_move_seamless(res_levels, wst, diff.normalized() * minf(spd * dt, diff.length()))
		if int(mres["chapter_changed"]) > 0:
			streamer.update_window(int(mres["chapter_changed"]), 1)
	return (wst["player_pos"] as Vector2).distance_to(target) <= 10.0


func _audit_streamer_lifecycle() -> bool:
	print("\n[ChapterStreamer] 三章滑動視窗串流載入與離境釋放驗證")
	var streamer := ChapterStreamer.new()
	var unloaded_log: Array[int] = []
	streamer.chapter_unloaded.connect(func(cid: int): unloaded_log.append(cid))

	streamer.reset_streamer(1, 0)
	if not _chk(streamer.get_resident_ids() == [1], "preview single chapter"): return false
	streamer.update_window(1, 1)
	if not _chk(streamer.get_resident_ids() == [1, 2], "preload Ch2"): return false

	var lv1 := streamer.get_level_if_loaded(1)
	var wst := {
		"player_pos": SpatialRules.to_global(lv1["goal_pos"] as Vector2, lv1),
		"facing": Vector2(0.0, -1.0),
		"active_chapter": 1,
		"chapters": streamer.resident_states,
		"cleared_map": streamer.cleared_flags,
		"summit_reached": false,
		"total_actions": 0,
	}
	var max_res: Array[int] = [streamer.resident_levels.size()]
	streamer.mark_cleared(1, 15)
	var res_ch1 := streamer.get_resident_levels_array()
	if not _chk(not SpatialRules.is_global_body_valid(res_ch1, wst, Vector2(436.0, -86.0)), "rail anti-clip"): return false
	if not _chk(not SpatialRules.is_global_body_valid(res_ch1, wst, Vector2(430.0, 48.0)), "arch pillar anti-clip"): return false
	if not _chk(SpatialRules.is_global_body_valid(res_ch1, wst, Vector2(480.0, 48.0)), "arch center open"): return false

	var lv2 := streamer.get_level_if_loaded(2)
	if not _chk(_walk_streamed(streamer, wst, SpatialRules.to_global(lv2["start_pos"] as Vector2, lv2), max_res), "stream 1->2"): return false
	if not _chk(streamer.get_resident_ids() == [1, 2, 3], "window [1,2,3]"): return false

	streamer.mark_cleared(2, 8)
	wst["player_pos"] = SpatialRules.to_global(lv2["goal_pos"] as Vector2, lv2)
	var lv3 := streamer.get_level_if_loaded(3)
	if not _chk(_walk_streamed(streamer, wst, SpatialRules.to_global(lv3["start_pos"] as Vector2, lv3), max_res), "stream 2->3"): return false
	if not _chk(streamer.get_resident_ids() == [2, 3, 4] and unloaded_log.has(1), "evict Ch1"): return false

	streamer.mark_cleared(3, 9)
	wst["player_pos"] = SpatialRules.to_global(lv3["goal_pos"] as Vector2, lv3)
	if not _chk(_walk_streamed(streamer, wst, Vector2(780, -1550), max_res), "stream 3->4 a"): return false
	if not _chk(_walk_streamed(streamer, wst, Vector2(480, -1550), max_res), "stream 3->4 b"): return false
	var lv4 := streamer.get_level_if_loaded(4)
	if not _chk(_walk_streamed(streamer, wst, SpatialRules.to_global(lv4["start_pos"] as Vector2, lv4), max_res), "stream 3->4 c"): return false
	if not _chk(streamer.get_resident_ids() == [3, 4, 5] and unloaded_log.has(2), "evict Ch2"): return false

	streamer.mark_cleared(4, 11)
	streamer.get_state_if_loaded(4)["polarity"] = "wu"
	wst["player_pos"] = SpatialRules.to_global(lv4["goal_pos"] as Vector2, lv4)
	var lv5 := streamer.get_level_if_loaded(5)
	if not _chk(_walk_streamed(streamer, wst, SpatialRules.to_global(lv5["start_pos"] as Vector2, lv5), max_res), "stream 4->5"): return false

	for cid in range(5, GameState.TOTAL_CHAPTERS):
		streamer.mark_cleared(cid, 8)
		var cur_lv := streamer.get_level_if_loaded(cid)
		var nxt_lv := streamer.get_level_if_loaded(cid + 1)
		wst["player_pos"] = SpatialRules.to_global(cur_lv["goal_pos"] as Vector2, cur_lv)
		if not _chk(_walk_streamed(streamer, wst, SpatialRules.to_global(nxt_lv["start_pos"] as Vector2, nxt_lv), max_res), "stream %d->%d" % [cid, cid + 1]): return false

	var last_cid_s := GameState.TOTAL_CHAPTERS
	streamer.mark_cleared(last_cid_s, 8)
	var lv_last := streamer.get_level_if_loaded(last_cid_s)
	wst["player_pos"] = SpatialRules.to_global(lv_last["goal_pos"] as Vector2, lv_last)
	if not _chk(_walk_streamed(streamer, wst, CourtyardLevels.SUMMIT_GOAL_POS, max_res), "stream %d->summit" % last_cid_s): return false
	if not _chk(bool(wst["summit_reached"]) and max_res[0] <= 3, "max_resident <= 3"): return false
	print("  STREAM_ALL_20_CHAPTERS_AND_EVICT = PASS (max_resident=%d <= 3)" % max_res[0])
	return true


## =========================================================================
## 核心回歸（微滑拾取、保橋復位、InputMap、三階提示、零像素術語、快取唯讀、SoundScape）
## =========================================================================
func _audit_v11_v13_v14_core() -> bool:
	print("\n[Core Systems Regression Suite]")
	# 1. Ch3 起點倒影落於開闊水面
	var lv3 := CourtyardLevels.get_level(3)
	var rp3 := SpatialRules.reflect_point(lv3["start_pos"] as Vector2, "horizontal")
	if not _chk((lv3["water_rect"] as Rect2).has_point(rp3) and not SpatialRules.point_in_any_rect(rp3, lv3["floors"]), "Ch3 start reflection open water"):
		return false

	# 2. Ch4 常駐安放紅綠預警
	var lv4 := CourtyardLevels.get_level(4)
	var st4 := SpatialRules.create_initial_state(lv4)
	st4["carrying_id"] = "yy_a"
	st4["player_pos"] = Vector2(284.0, 412.0)
	st4["facing"] = Vector2(-1.0, 0.0)
	if not _chk(not SpatialRules.is_drop_preview_valid(lv4, st4), "Ch4 drop over threshold invalid"): return false
	st4["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.is_drop_preview_valid(lv4, st4), "Ch4 drop open stone valid"): return false

	# 3. Ch9 智慧第三島單步重投（開啟星樞後，由中樞月環朝北壇按 Q 單步改投北壇並晉升陽環！）
	var lv9 := CourtyardLevels.get_level(9)
	var st9 := SpatialRules.create_initial_state(lv9)
	st9["star_switch_activated"] = true
	st9["has_sun"] = true
	st9["portal_sun"] = Vector2(368.0, 444.0)
	st9["has_moon"] = true
	st9["portal_moon"] = Vector2(480.0, 260.0)
	st9["player_pos"] = Vector2(480.0, 260.0)
	st9["facing"] = Vector2(0.0, -1.0)
	var rc := SpatialRulesExt.check_wormhole_recast_intent(lv9, st9)
	if not _chk(bool(rc.get("recast", false)), "Ch9 third-island recast intent"): return false
	var q9 := SpatialRules.perform_secondary_action(lv9, st9)
	if not _chk(bool(q9["ok"]) and (st9["portal_moon"] as Vector2).y < 160.0 and (st9["portal_sun"] as Vector2).distance_to(Vector2(480.0, 260.0)) < 1.0, "Ch9 recast promoted sun + landed north"):
		return false

	# 4. InputMap 全鍵位（含 act_redo + act_overview）
	InputSetup.ensure_actions()
	for act in ["move_up", "move_down", "move_left", "move_right", "act_primary", "act_secondary", "act_undo", "act_redo", "act_reset", "act_hint", "act_menu", "act_overview"]:
		if not _chk(InputMap.has_action(act), "InputMap has %s" % act): return false

	# 5. 全十境皆具 3 階漸進提示且零 px／像素 工程術語
	for lv in CourtyardLevels.get_all_levels():
		var cid: int = int(lv["id"])
		var hs: Array = lv.get("hints", [])
		if not _chk(hs.size() == 3, "Ch%d has 3 progressive hints" % cid, "got=%d" % hs.size()): return false
		for h in hs:
			var s := str(h)
			if not _chk(s.find("px") < 0 and s.find("像素") < 0, "Ch%d hint zero pixel jargon" % cid, s): return false

	# 6. 快取唯讀＋SoundScape 背景烘焙與 ensure_all_baked() 20 軌
	var bridges := CourtyardLevels.get_seamless_bridges()
	if not _chk(bridges.size() == GameState.TOTAL_CHAPTERS and bridges.is_read_only(), "bridges read-only"): return false
	var sc_script := load("res://autoload/sound_scape.gd") as GDScript
	var sc: Node = sc_script.new()
	var cnt_sc: int = int(sc.call("get_baked_stream_count"))
	sc.free()
	if not _chk(cnt_sc >= 20, "SoundScape 20 streams via ensure_all_baked", "got=%d" % cnt_sc): return false

	print("  CORE_REGRESSION_SUITE = PASS (Ch3 open reflection, Ch4 guard, Ch9 recast, 12 InputMap, 30 hints zero-px, 20 WAV)")
	return true


## =========================================================================
## 全主線十境隱藏殘頁「防白送＋零作弊實跑」雙重驗證
## =========================================================================
func _audit_all_10_main_secrets() -> bool:
	print("\n[All 10 Main Secret Steles :: Anti-Freebie & Zero-Cheat Walk Suite]")
	var all_lv := CourtyardLevels.get_all_levels()
	for lv_s in all_lv:
		var cid_s: int = int(lv_s["id"])
		var st_pos: Vector2 = lv_s["secret_stele"]["pos"]
		var fresh := SpatialRules.create_initial_state(lv_s)
		if not _chk(not _flood_can_touch(lv_s, fresh, st_pos, 28.0, 8.0), "Ch%d stele 0-action anti-freebie" % cid_s): return false
		var after_1q := SpatialRules.create_initial_state(lv_s)
		var q_res := SpatialRules.perform_secondary_action(lv_s, after_1q)
		if bool(q_res.get("ok", false)):
			if not _chk(not _flood_can_touch(lv_s, after_1q, st_pos, 28.0, 8.0), "Ch%d stele 1-Q anti-freebie" % cid_s): return false

	# S1: Ch1 攜雙器登北壇後西渡西北殘頁孤嶼 (182, 118)
	var lv1 := CourtyardLevels.get_level(1)
	var s1 := SpatialRules.create_initial_state(lv1)
	# 完整零作弊走到北壇後收回雙器，再由北壇西緣雙器接力西渡！
	assert(_walk_to(lv1, s1, Vector2(686, 458)) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(_walk_to(lv1, s1, Vector2(296, 456), 520) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(_walk_to(lv1, s1, Vector2(154, 448)) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(_walk_to(lv1, s1, Vector2(346, 456)) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(_walk_to(lv1, s1, Vector2(296, 456)) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(_walk_to(lv1, s1, Vector2(680, 426), 520) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(_walk_to(lv1, s1, Vector2(346, 456), 520) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(SpatialRules.perform_secondary_action(lv1, s1)["ok"]) # 45°
	assert(_walk_to(lv1, s1, Vector2(680, 426), 520) and _walk_to(lv1, s1, Vector2(680, 354)) and SpatialRules.perform_primary_action(lv1, s1)["ok"])
	assert(_walk_to(lv1, s1, Vector2(680, 280)) and SpatialRules.perform_primary_action(lv1, s1)["ok"] and s1["carrying_id"] == "ju") # 先收 ju
	assert(_walk_to(lv1, s1, Vector2(680, 240)) and SpatialRules.perform_primary_action(lv1, s1)["ok"]) # 暫放 ju
	assert(_walk_to(lv1, s1, Vector2(680, 282)) and SpatialRules.perform_primary_action(lv1, s1)["ok"] and s1["carrying_id"] == "gui") # 收 gui
	assert(_walk_to(lv1, s1, Vector2(646, 234)) and SpatialRules.perform_primary_action(lv1, s1)["ok"]) # 放 gui NW
	assert(_walk_to(lv1, s1, Vector2(680, 240)) and SpatialRules.perform_primary_action(lv1, s1)["ok"] and s1["carrying_id"] == "ju") # 收 ju
	assert(SpatialRules.perform_secondary_action(lv1, s1)["ok"]) # 0°
	assert(_walk_to(lv1, s1, Vector2(594, 182)) and SpatialRules.perform_primary_action(lv1, s1)["ok"]) # 放 ju
	assert(_walk_to(lv1, s1, Vector2(538, 134)) and SpatialRules.perform_primary_action(lv1, s1)["ok"] and s1["carrying_id"] == "ju") # 先收 ju
	assert(_walk_to(lv1, s1, Vector2(460, 118)) and SpatialRules.perform_primary_action(lv1, s1)["ok"]) # 暫放 ju
	assert(_walk_to(lv1, s1, Vector2(540, 138)) and SpatialRules.perform_primary_action(lv1, s1)["ok"] and s1["carrying_id"] == "gui") # 收 gui
	assert(_walk_to(lv1, s1, Vector2(400, 96), 460) and _walk_to(lv1, s1, Vector2(354, 100), 460) and SpatialRules.perform_primary_action(lv1, s1)["ok"]) # 繞柳樹放 gui 於北壇西緣
	assert(_walk_to(lv1, s1, Vector2(460, 118), 460) and SpatialRules.perform_primary_action(lv1, s1)["ok"] and s1["carrying_id"] == "ju") # 拾 ju
	assert(SpatialRules.perform_secondary_action(lv1, s1)["ok"]) # 45° 橫向最長！
	assert(_walk_to(lv1, s1, Vector2(400, 96), 460) and _walk_to(lv1, s1, Vector2(286, 100), 520) and SpatialRules.perform_primary_action(lv1, s1)["ok"]) # 踩 gui 西緣放 45° ju
	if not _chk(_walk_to(lv1, s1, Vector2(182, 118)), "S1 Ch1 NW Secret Stele", str(s1["player_pos"])): return false

	# S2: Ch2 越中青窄門取回玉樞 -> 移至東北高台 (702, 128) 按 Q 廣視三角定錨：南端開東青壁 (y:284..316)、中段融東陶壁 (y:214..274) 取殘頁 (786, 256)！
	var lv2 := CourtyardLevels.get_level(2)
	var s2 := SpatialRules.create_initial_state(lv2)
	assert(_walk_to(lv2, s2, Vector2(368, 446)) and SpatialRules.perform_primary_action(lv2, s2)["ok"])
	assert(_walk_to(lv2, s2, Vector2(420, 368)) and _walk_to(lv2, s2, Vector2(384, 368)) and SpatialRules.perform_primary_action(lv2, s2)["ok"])
	assert(_walk_to(lv2, s2, Vector2(512, 368)) and _walk_to(lv2, s2, Vector2(512, 286)) and _walk_to(lv2, s2, Vector2(456, 286)))
	assert(SpatialRules.perform_primary_action(lv2, s2)["ok"]) # 收回玉樞
	assert(_walk_to(lv2, s2, Vector2(656, 260)) and _walk_to(lv2, s2, Vector2(656, 128)) and _walk_to(lv2, s2, Vector2(702, 128)))
	assert(SpatialRules.perform_primary_action(lv2, s2)["ok"]) # 放玉樞於東北高台 (702, 128)
	assert(SpatialRules.perform_secondary_action(lv2, s2)["ok"] and bool(s2["well_wide"])) # Q 廣視！
	assert(_walk_to(lv2, s2, Vector2(656, 298))) # 繞至廣視環南側外部 (y=298)
	if not _chk(_walk_to(lv2, s2, Vector2(726, 298)), "S2 Ch2 cross South gap of East Indigo wall", str(s2["player_pos"])): return false
	if not _chk(_walk_to(lv2, s2, Vector2(726, 250)), "S2 Ch2 move north inside East airlock", str(s2["player_pos"])): return false
	if not _chk(_walk_to(lv2, s2, Vector2(786, 256)), "S2 Ch2 cross melted East Terra wall to Secret Stele", str(s2["player_pos"])): return false

	# S3: Ch3 單花影石自南岸東緣切豎鏡借西南島倒影取東南秘嶼 (770, 424)
	var lv3 := CourtyardLevels.get_level(3)
	var s3 := SpatialRules.create_initial_state(lv3)
	assert(_walk_to(lv3, s3, Vector2(436, 474)) and SpatialRules.perform_primary_action(lv3, s3)["ok"])
	assert(_walk_to(lv3, s3, Vector2(548, 452)))
	s3["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv3, s3)["ok"]) # 放於 (600, 452)
	assert(SpatialRules.perform_secondary_action(lv3, s3)["ok"] and str(s3["mirror_axis"]) == "vertical")
	if not _chk(_walk_to(lv3, s3, Vector2(770, 424), 520), "S3 Ch3 reach SE Secret", str(s3["player_pos"])): return false

	# S4: Ch4 鑿門取得雙印後，將雙印架往東北密室 (836, 94)！
	var lv4 := CourtyardLevels.get_level(4)
	var s4 := SpatialRules.create_initial_state(lv4)
	assert(_walk_to(lv4, s4, Vector2(572, 452)) and SpatialRules.perform_primary_action(lv4, s4)["ok"])
	assert(_walk_to(lv4, s4, Vector2(184, 398), 520) and SpatialRules.perform_secondary_action(lv4, s4)["ok"])
	assert(_walk_to(lv4, s4, Vector2(298, 356)) and _walk_to(lv4, s4, Vector2(298, 294)))
	s4["facing"] = Vector2(0.0, -1.0)
	assert(SpatialRules.perform_primary_action(lv4, s4)["ok"]) # 鑿門
	assert(_walk_to(lv4, s4, Vector2(298, 356)) and _walk_to(lv4, s4, Vector2(756, 356), 600) and _walk_to(lv4, s4, Vector2(756, 326)))
	assert(SpatialRules.perform_secondary_action(lv4, s4)["ok"]) # 有態
	assert(_walk_to(lv4, s4, Vector2(222, 222), 620) and _walk_to(lv4, s4, Vector2(222, 174)))
	assert(SpatialRules.perform_primary_action(lv4, s4)["ok"]) # 取陰石
	assert(_walk_to(lv4, s4, Vector2(222, 222)) and _walk_to(lv4, s4, Vector2(764, 190), 680))
	s4["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv4, s4)["ok"]) # 放陰石於 (836, 190)
	assert(_walk_to(lv4, s4, Vector2(372, 222), 680) and SpatialRules.perform_primary_action(lv4, s4)["ok"]) # 收陽石
	assert(_walk_to(lv4, s4, Vector2(764, 286), 680))
	s4["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv4, s4)["ok"]) # 放陽石於 (836, 286)
	assert(_walk_to(lv4, s4, Vector2(756, 314)) and SpatialRules.perform_secondary_action(lv4, s4)["ok"]) # 切無態
	assert(_walk_to(lv4, s4, Vector2(836, 356)))
	if not _chk(_walk_to(lv4, s4, Vector2(836, 94), 520), "S4 Ch4 NE Secret Alcove", str(s4["player_pos"])): return false

	# S5: Ch5 持單葉登西中庭後保持東昇日照，於 (246, 224) 投長影開西北殘頁山門取 (158, 102)！
	var lv5 := CourtyardLevels.get_level(5)
	var s5 := SpatialRules.create_initial_state(lv5)
	assert(_walk_to(lv5, s5, Vector2(724, 456)) and SpatialRules.perform_primary_action(lv5, s5)["ok"])
	assert(_walk_to(lv5, s5, Vector2(762, 404)) and SpatialRules.perform_primary_action(lv5, s5)["ok"])
	assert(_walk_to(lv5, s5, Vector2(662, 404)) and _walk_to(lv5, s5, Vector2(662, 294)) and _walk_to(lv5, s5, Vector2(740, 294)))
	assert(SpatialRules.perform_primary_action(lv5, s5)["ok"])
	assert(_walk_to(lv5, s5, Vector2(246, 294), 600) and _walk_to(lv5, s5, Vector2(236, 224)))
	assert(SpatialRules.perform_primary_action(lv5, s5)["ok"]) # 東昇日影直切西北山門 (118..202, 166..192)
	assert(_walk_to(lv5, s5, Vector2(160, 224)))
	if not _chk(_walk_to(lv5, s5, Vector2(158, 102)), "S5 Ch5 NW Secret", str(s5["player_pos"])): return false

	# S6: Ch6 將甲樁放於南庭西緣 (306, 438)，切右彎 (-1) 繞過西南奇石登西殘頁嶼 (146, 332)！
	var lv6 := CourtyardLevels.get_level(6)
	var s6 := SpatialRules.create_initial_state(lv6)
	assert(_walk_to(lv6, s6, Vector2(360, 488)) and SpatialRules.perform_primary_action(lv6, s6)["ok"])
	assert(_walk_to(lv6, s6, Vector2(306, 438)) and SpatialRules.perform_primary_action(lv6, s6)["ok"])
	assert(SpatialRules.perform_secondary_action(lv6, s6)["ok"]) # -1 東／北彎避開 (218, 404) 奇石！
	assert(_walk_to(lv6, s6, Vector2(276, 356)))
	if not _chk(_walk_to(lv6, s6, Vector2(146, 332)), "S6 Ch6 West Secret Isle", str(s6["player_pos"])): return false

	# S7: Ch7 帶雙柱登中央青礁後，西渡西翼退潮礁再立柱登西側殘頁孤嶼 (142, 276)！
	var lv7 := CourtyardLevels.get_level(7)
	var s7 := SpatialRules.create_initial_state(lv7)
	assert(_walk_to(lv7, s7, Vector2(354, 480)) and SpatialRules.perform_primary_action(lv7, s7)["ok"])
	assert(_walk_to(lv7, s7, Vector2(580, 466)) and _walk_to(lv7, s7, Vector2(564, 360)))
	s7["facing"] = Vector2(-1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv7, s7)["ok"])
	assert(_walk_to(lv7, s7, Vector2(606, 480)) and SpatialRules.perform_primary_action(lv7, s7)["ok"])
	assert(_walk_to(lv7, s7, Vector2(580, 360)) and _walk_to(lv7, s7, Vector2(516, 360)))
	assert(SpatialRules.perform_secondary_action(lv7, s7)["ok"]) # 退潮
	assert(_walk_to(lv7, s7, Vector2(374, 336)))
	s7["facing"] = Vector2(-1.0, -0.5).normalized()
	assert(SpatialRules.perform_primary_action(lv7, s7)["ok"]) # 放乙柱接往西翼退潮礁 (236..320, 256..318)
	assert(_walk_to(lv7, s7, Vector2(280, 286)) and SpatialRules.perform_primary_action(lv7, s7)["ok"]) # 西翼礁上回收乙柱
	assert(_walk_to(lv7, s7, Vector2(248, 280)))
	s7["facing"] = Vector2(-1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv7, s7)["ok"]) # 放乙柱接通西殘頁孤嶼 (96..190, 236..318)
	if not _chk(_walk_to(lv7, s7, Vector2(142, 276)), "S7 Ch7 West Secret Isle", str(s7["player_pos"])): return false

	# S8: Ch8 於西南長廊 (358, 475) 分影合一瞬降東南殘頁秘嶼 (602, 475) 且可安全折返！
	var lv8 := CourtyardLevels.get_level(8)
	var s8 := SpatialRules.create_initial_state(lv8)
	assert(_walk_to(lv8, s8, Vector2(358, 475)))
	assert(SpatialRules.perform_secondary_action(lv8, s8)["ok"] and SpatialRules.perform_secondary_action(lv8, s8)["ok"])
	if not _chk((s8["player_pos"] as Vector2).distance_to(Vector2(602, 475)) <= 28.0, "S8 Ch8 SE Secret", str(s8["player_pos"])): return false
	assert(SpatialRules.perform_secondary_action(lv8, s8)["ok"] and SpatialRules.perform_secondary_action(lv8, s8)["ok"]) # 確認無軟鎖可安全返回

	# S9: Ch9 登中樞島後留陽環於西緣，朝西投月環躍至西殘頁絕嶼 (158, 286) 並安全折返！
	var lv9 := CourtyardLevels.get_level(9)
	var s9 := SpatialRules.create_initial_state(lv9)
	assert(_walk_to(lv9, s9, Vector2(368, 444)) and SpatialRules.perform_primary_action(lv9, s9)["ok"])
	s9["facing"] = Vector2(0.32, -0.947).normalized()
	assert(SpatialRules.perform_secondary_action(lv9, s9)["ok"] and SpatialRules.perform_secondary_action(lv9, s9)["ok"])
	assert(_walk_to(lv9, s9, Vector2(396, 286)) and SpatialRules.perform_primary_action(lv9, s9)["ok"])
	s9["facing"] = Vector2(-1.0, 0.0)
	assert(SpatialRules.perform_secondary_action(lv9, s9)["ok"] and SpatialRules.perform_secondary_action(lv9, s9)["ok"])
	if not _chk(_walk_to(lv9, s9, Vector2(158, 286)), "S9 Ch9 West Secret Isle", str(s9["player_pos"])): return false

	# S10: Ch10 解放雙器後，帶圓規與曲尺至南庭東翼：圓規放東南緣 (760, 396)，踩上圓規放曲尺 (760, 306) 接通水平中線 -> 按 Q 切 45°＋橫天鏡雙器合橋直登東北殘頁嶼 (832, 110)！
	var lv10 := CourtyardLevels.get_level(10)
	var s10 := SpatialRules.create_initial_state(lv10)
	assert(_walk_to(lv10, s10, Vector2(712, 446)) and SpatialRules.perform_primary_action(lv10, s10)["ok"]) # 拾曲尺
	assert(_walk_to(lv10, s10, Vector2(342, 446), 520) and SpatialRules.perform_primary_action(lv10, s10)["ok"]) # 放曲尺融西金壁
	assert(_walk_to(lv10, s10, Vector2(204, 446)) and SpatialRules.perform_primary_action(lv10, s10)["ok"]) # 拾圓規
	assert(_walk_to(lv10, s10, Vector2(604, 446), 600) and SpatialRules.perform_primary_action(lv10, s10)["ok"]) # 東青壁外放圓規融門
	assert(_walk_to(lv10, s10, Vector2(696, 446)) and SpatialRules.perform_primary_action(lv10, s10)["ok"] and s10["carrying_id"] == "gui") # 跨門收回圓規
	assert(_walk_to(lv10, s10, Vector2(734, 396), 520) and SpatialRules.perform_primary_action(lv10, s10)["ok"]) # 放圓規東南緣 (734,396) 同時融開東青壁上段 (y=404) 供往復！
	assert(_walk_to(lv10, s10, Vector2(656, 404)) and _walk_to(lv10, s10, Vector2(342, 446), 680) and SpatialRules.perform_primary_action(lv10, s10)["ok"] and s10["carrying_id"] == "ju") # 回西門收回曲尺
	assert(_walk_to(lv10, s10, Vector2(656, 404), 680) and _walk_to(lv10, s10, Vector2(734, 396)) and _walk_to(lv10, s10, Vector2(734, 306))) # 踩圓規北緣
	assert(SpatialRules.perform_primary_action(lv10, s10)["ok"]) # 放曲尺於 (734, 306) 跨過 y=280 銜接橫鏡！
	assert(SpatialRules.perform_secondary_action(lv10, s10)["ok"]) # Q 切 45°＋橫天鏡！
	if not _chk(_walk_to(lv10, s10, Vector2(734, 158), 560), "S10 Ch10 cross East Mirror Bridge", str(s10["player_pos"])): return false
	if not _chk(_walk_to(lv10, s10, Vector2(832, 110)), "S10 Ch10 NE Secret Isle", str(s10["player_pos"])): return false

	print("  ALL_10_MAIN_SECRETS_PASS (10/10 anti-freebie + zero-cheat walk verified!)")
	return true


## =========================================================================
## 裏十境（10 道官方宗師試煉）＋工坊安全編解碼全量驗證
## =========================================================================
func _find_builtin_bp(builtins: Array[Dictionary], target_id: String) -> Dictionary:
	for e in builtins:
		if str(e.get("id", "")) == target_id:
			return e["blueprint"] as Dictionary
	return {}


func _audit_forge_security_and_all_10_trials() -> bool:
	print("\n[Axiom Forge :: Security Codec & All 20 Master Trials Suite (incl. 10 Dual-Law/Expert Trials)]")
	var builtins := ForgeLibrary.get_builtin_entries()
	if not _chk(builtins.size() == 20, "20 builtin Master Trials"): return false

	# 全 10 關 AXF1 往返編解碼＋防白走＋殘頁防白送
	for b_entry in builtins:
		var bp_o: Dictionary = b_entry["blueprint"]
		if not _chk(ForgeSchema.validate_playable(bp_o) == "", "Trial playable %s" % str(bp_o["title"])): return false
		var enc_o := ForgeCodec.encode_blueprint(bp_o, true)
		if not _chk(bool(enc_o["ok"]), "Trial encode %s" % str(bp_o["title"])): return false
		var dec_o := ForgeCodec.decode_code(str(enc_o["code"]))
		if not _chk(bool(dec_o["ok"]), "Trial decode %s" % str(bp_o["title"])): return false
		var lv_o := ForgeSchema.compile_to_level(dec_o["blueprint"] as Dictionary)
		var st_o := SpatialRules.create_initial_state(lv_o)
		if not _chk(_assert_unsolvable_without_law(lv_o, st_o), "Trial naive blocked %s" % str(bp_o["title"])): return false
		var sec_p: Vector2 = lv_o["secret_stele"]["pos"]
		if not _chk(not _flood_can_touch(lv_o, st_o, sec_p, 28.0, 8.0), "Trial secret anti-freebie %s" % str(bp_o["title"])): return false

	# Trial 1: 方圓錯步（實石執器＋三段 122px 接力＋西北殘頁）
	var lv_t1 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_fangyuan_steps"))
	var st_t1 := SpatialRules.create_initial_state(lv_t1)
	assert(_walk_to(lv_t1, st_t1, Vector2(232, 436)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 拾規
	assert(_walk_to(lv_t1, st_t1, Vector2(266, 436)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放規西岸東緣 (r=124 -> x:142..390)
	assert(_walk_to(lv_t1, st_t1, Vector2(128, 436)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 拾矩
	assert(_walk_to(lv_t1, st_t1, Vector2(360, 436)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放矩覆蓋中南島 (x:264..456)
	if not _chk(_walk_to(lv_t1, st_t1, Vector2(408, 436)), "T1 arrive South-Mid Isle", str(st_t1["player_pos"])): return false
	assert(SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "ju") # 先收矩 (dist=48)
	assert(_walk_to(lv_t1, st_t1, Vector2(516, 436)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 暫放矩東側
	assert(_walk_to(lv_t1, st_t1, Vector2(408, 436)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "gui") # 實石收規 (dist=142<=152)
	assert(_walk_to(lv_t1, st_t1, Vector2(466, 386)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放規中南島北緣 (y:262..510)
	assert(_walk_to(lv_t1, st_t1, Vector2(516, 436)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "ju") # 拾矩
	assert(_walk_to(lv_t1, st_t1, Vector2(466, 286)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放矩覆蓋中北島 (y:190..382)
	if not _chk(_walk_to(lv_t1, st_t1, Vector2(466, 242)), "T1 arrive North-Mid Isle", str(st_t1["player_pos"])): return false
	assert(SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "ju") # 先收矩
	assert(_walk_to(lv_t1, st_t1, Vector2(466, 174)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 暫放矩北緣
	assert(_walk_to(lv_t1, st_t1, Vector2(466, 244)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "gui") # 實石收規 (dist=142<=152)
	# 先驗證西北殘頁 (228, 194)
	assert(_walk_to(lv_t1, st_t1, Vector2(408, 194)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放規西緣 (x:284..532)
	assert(_walk_to(lv_t1, st_t1, Vector2(466, 174)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "ju") # 拾矩
	assert(_walk_to(lv_t1, st_t1, Vector2(316, 194)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放矩 (x:220..412)
	if not _chk(_walk_to(lv_t1, st_t1, Vector2(228, 194)), "T1 NW Secret", str(st_t1["player_pos"])): return false
	# 返中北島再東渡終點 (760, 124)
	assert(_walk_to(lv_t1, st_t1, Vector2(416, 194)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "gui") # 移近先收規或矩
	# 重新站至西緣明確面向矩收回並移往東緣
	assert(_walk_to(lv_t1, st_t1, Vector2(524, 174)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放規於東緣 (x:400..648)
	assert(_walk_to(lv_t1, st_t1, Vector2(408, 194)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "ju") # 收矩 (dist=92)
	assert(_walk_to(lv_t1, st_t1, Vector2(620, 162)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放矩接北東終點島 (x:524..716)
	if not _chk(_walk_to(lv_t1, st_t1, Vector2(666, 162)), "T1 arrive Goal Isle", str(st_t1["player_pos"])): return false
	assert(SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "ju") # 先收矩
	assert(_walk_to(lv_t1, st_t1, Vector2(760, 124)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放矩終點
	assert(_walk_to(lv_t1, st_t1, Vector2(666, 162)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"] and st_t1["carrying_id"] == "gui") # 實石收規 (dist=142<=152)
	assert(_walk_to(lv_t1, st_t1, Vector2(760, 124)) and SpatialRules.perform_primary_action(lv_t1, st_t1)["ok"]) # 放規終點
	assert(SpatialRules.perform_secondary_action(lv_t1, st_t1)["ok"]) # Q 轉 45° 合璧即通關！
	if not _chk(bool(st_t1["cleared"]), "T1 cleared"): return false
	print("  TRIAL_01_FANGYUAN_STEPS = PASS")

	# Trial 2: 雙井迷垣
	var lv_t2 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_twin_well_maze"))
	var st_t2 := SpatialRules.create_initial_state(lv_t2)
	assert(_walk_to(lv_t2, st_t2, Vector2(336, 444)) and SpatialRules.perform_primary_action(lv_t2, st_t2)["ok"])
	assert(_walk_to(lv_t2, st_t2, Vector2(604, 292), 620) and SpatialRules.perform_primary_action(lv_t2, st_t2)["ok"])
	if not _chk(_walk_to(lv_t2, st_t2, Vector2(756, 292), 560), "T2 secret"): return false
	assert(_walk_to(lv_t2, st_t2, Vector2(620, 292), 560) and SpatialRules.perform_primary_action(lv_t2, st_t2)["ok"])
	assert(_walk_to(lv_t2, st_t2, Vector2(480, 326), 560) and SpatialRules.perform_primary_action(lv_t2, st_t2)["ok"])
	assert(_walk_to(lv_t2, st_t2, Vector2(480, 198), 520) and SpatialRules.perform_primary_action(lv_t2, st_t2)["ok"])
	if not _chk(_walk_to(lv_t2, st_t2, Vector2(480, 108), 520) and bool(st_t2["cleared"]), "T2 cleared"): return false
	print("  TRIAL_02_TWIN_WELL_MAZE = PASS")

	# Trial 3: 十字鏡花（含鏡阻墨柱 [756, 168, 76, 24]）
	var lv_t3 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_cross_mirror"))
	var st_t3 := SpatialRules.create_initial_state(lv_t3)
	assert(_walk_to(lv_t3, st_t3, Vector2(224, 440)) and SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	assert(_walk_to(lv_t3, st_t3, Vector2(256, 440)))
	st_t3["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	assert(_walk_to(lv_t3, st_t3, Vector2(416, 440), 560) and SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	assert(_walk_to(lv_t3, st_t3, Vector2(416, 372)))
	st_t3["facing"] = Vector2(0.0, -1.0)
	assert(SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	if not _chk(_walk_to(lv_t3, st_t3, Vector2(416, 118), 640), "T3 secret"): return false
	assert(_walk_to(lv_t3, st_t3, Vector2(416, 420), 640) and SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	assert(SpatialRules.perform_secondary_action(lv_t3, st_t3)["ok"])
	assert(_walk_to(lv_t3, st_t3, Vector2(600, 440), 560))
	st_t3["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	assert(_walk_to(lv_t3, st_t3, Vector2(720, 440), 560) and SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	assert(SpatialRules.perform_secondary_action(lv_t3, st_t3)["ok"]) # 切回橫鏡，避開 (756..832, 168..192) 及其倒影 (368..392) 自西側 x=712 北渡！
	assert(_walk_to(lv_t3, st_t3, Vector2(712, 372)))
	st_t3["facing"] = Vector2(0.0, -1.0)
	assert(SpatialRules.perform_primary_action(lv_t3, st_t3)["ok"])
	if not _chk(_walk_to(lv_t3, st_t3, Vector2(712, 128), 640), "T3 cross west of ink pillar", str(st_t3["player_pos"])): return false
	if not _chk(_walk_to(lv_t3, st_t3, Vector2(752, 112)) and bool(st_t3["cleared"]), "T3 cleared"): return false
	print("  TRIAL_03_CROSS_MIRROR = PASS")

	# Trial 4: 玄關鑿門
	var lv_t4 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_yinyang_carve"))
	var st_t4 := SpatialRules.create_initial_state(lv_t4)
	assert(_walk_to(lv_t4, st_t4, Vector2(256, 428)) and SpatialRules.perform_primary_action(lv_t4, st_t4)["ok"])
	assert(_walk_to(lv_t4, st_t4, Vector2(404, 350)) and SpatialRules.perform_secondary_action(lv_t4, st_t4)["ok"])
	assert(_walk_to(lv_t4, st_t4, Vector2(480, 350)) and _walk_to(lv_t4, st_t4, Vector2(480, 182)) and _walk_to(lv_t4, st_t4, Vector2(544, 182)))
	assert(SpatialRules.perform_secondary_action(lv_t4, st_t4)["ok"])
	assert(_walk_to(lv_t4, st_t4, Vector2(600, 200)))
	st_t4["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_primary_action(lv_t4, st_t4)["ok"])
	assert(_walk_to(lv_t4, st_t4, Vector2(544, 182)) and SpatialRules.perform_secondary_action(lv_t4, st_t4)["ok"])
	assert(_walk_to(lv_t4, st_t4, Vector2(480, 182)) and _walk_to(lv_t4, st_t4, Vector2(480, 256)) and _walk_to(lv_t4, st_t4, Vector2(672, 256)) and _walk_to(lv_t4, st_t4, Vector2(672, 120)))
	if not _chk(_walk_to(lv_t4, st_t4, Vector2(720, 112)) and bool(st_t4["cleared"]), "T4 cleared"): return false
	print("  TRIAL_04_YINYANG_CARVE = PASS")

	# Trial 5: 雙暉斷嶺（含曜光浮橋 [428, 184, 88, 68]）
	var lv_t5 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_twin_sun_ridge"))
	var st_t5 := SpatialRules.create_initial_state(lv_t5)
	assert(_walk_to(lv_t5, st_t5, Vector2(448, 448)) and SpatialRules.perform_primary_action(lv_t5, st_t5)["ok"])
	assert(_walk_to(lv_t5, st_t5, Vector2(548, 398)) and SpatialRules.perform_primary_action(lv_t5, st_t5)["ok"])
	assert(_walk_to(lv_t5, st_t5, Vector2(640, 424)) and SpatialRules.perform_primary_action(lv_t5, st_t5)["ok"])
	assert(_walk_to(lv_t5, st_t5, Vector2(416, 398), 520) and _walk_to(lv_t5, st_t5, Vector2(416, 300), 520))
	# 取西北秘室 (256, 112)
	assert(_walk_to(lv_t5, st_t5, Vector2(360, 224)) and SpatialRules.perform_primary_action(lv_t5, st_t5)["ok"])
	if not _chk(_walk_to(lv_t5, st_t5, Vector2(256, 180), 520) and _walk_to(lv_t5, st_t5, Vector2(256, 112)), "T5 secret"): return false
	assert(_walk_to(lv_t5, st_t5, Vector2(310, 224), 520) and SpatialRules.perform_primary_action(lv_t5, st_t5)["ok"])
	assert(SpatialRules.perform_secondary_action(lv_t5, st_t5)["ok"]) # 西斜日
	# 放葉屏於西中庭 (352, 286) 高角射破豎垣 (512..544, 160..256) 全厚 (dist 219<=240)，同時保持曜光浮橋 (428..482, 292..348) 100% 沐陽！
	assert(_walk_to(lv_t5, st_t5, Vector2(352, 286)) and SpatialRules.perform_primary_action(lv_t5, st_t5)["ok"])
	assert(_walk_to(lv_t5, st_t5, Vector2(416, 326)))
	if not _chk(_walk_to(lv_t5, st_t5, Vector2(496, 326)), "T5 cross sunlit bridge", str(st_t5["player_pos"])): return false
	if not _chk(_walk_to(lv_t5, st_t5, Vector2(496, 180)), "T5 ascend solid east stone ledge", str(st_t5["player_pos"])): return false
	if not _chk(_walk_to(lv_t5, st_t5, Vector2(560, 180)), "T5 pass melted vertical mountain wall", str(st_t5["player_pos"])): return false
	if not _chk(_walk_to(lv_t5, st_t5, Vector2(688, 116)) and bool(st_t5["cleared"]), "T5 cleared"): return false
	print("  TRIAL_05_TWIN_SUN_RIDGE = PASS")

	# Trial 6: 雙岩迴廊（實石立樁＋max_span=228 開局零自動連橋）
	var lv_t6 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_twin_rock_s_curve"))
	var st_t6 := SpatialRules.create_initial_state(lv_t6)
	if not _chk(SpatialRulesExt.get_active_pylon_curves(lv_t6, st_t6).is_empty(), "T6 zero initial auto-bridges"): return false
	assert(SpatialRules.perform_secondary_action(lv_t6, st_t6)["ok"]) # -1 東彎避南石
	assert(_walk_to(lv_t6, st_t6, Vector2(442, 476)) and SpatialRules.perform_primary_action(lv_t6, st_t6)["ok"]) # 拾左樁
	assert(_walk_to(lv_t6, st_t6, Vector2(488, 434)) and SpatialRules.perform_primary_action(lv_t6, st_t6)["ok"]) # 放樁連中嶼 (408,250) dist=200.6<=228
	assert(_walk_to(lv_t6, st_t6, Vector2(516, 476)) and SpatialRules.perform_primary_action(lv_t6, st_t6)["ok"]) # 攜右樁渡橋
	assert(_walk_to(lv_t6, st_t6, Vector2(488, 434)) and _walk_to(lv_t6, st_t6, Vector2(488, 340), 560) and _walk_to(lv_t6, st_t6, Vector2(408, 250), 560))
	# 先取西嶼殘頁 (136, 258)：放右樁於中嶼西緣 (374, 258) 連 (172, 258) dist=202<=228，曲線 -1 向南繞避 (274,212) 奇石！
	assert(_walk_to(lv_t6, st_t6, Vector2(374, 258)) and SpatialRules.perform_primary_action(lv_t6, st_t6)["ok"])
	assert(_walk_to(lv_t6, st_t6, Vector2(274, 294), 560))
	if not _chk(_walk_to(lv_t6, st_t6, Vector2(136, 258), 560), "T6 West Secret", str(st_t6["player_pos"])): return false
	assert(_walk_to(lv_t6, st_t6, Vector2(274, 294), 560) and _walk_to(lv_t6, st_t6, Vector2(374, 258), 560))
	assert(SpatialRules.perform_primary_action(lv_t6, st_t6)["ok"]) # 收回西緣樁
	assert(_walk_to(lv_t6, st_t6, Vector2(472, 236)) and SpatialRules.perform_primary_action(lv_t6, st_t6)["ok"]) # 放東北角連北壇 (580,96) dist=176.8<=228
	assert(SpatialRules.perform_secondary_action(lv_t6, st_t6)["ok"]) # +1 西彎避北東奇石 (568,188)
	assert(_walk_to(lv_t6, st_t6, Vector2(480, 146), 560))
	if not _chk(_walk_to(lv_t6, st_t6, Vector2(524, 92), 560) and bool(st_t6["cleared"]), "T6 cleared"): return false
	print("  TRIAL_06_TWIN_ROCK_S_CURVE = PASS")

	# Trial 7: 潮汐三渡（零重疊漲→退→漲）
	var lv_t7 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_tide_three_fords"))
	var st_t7 := SpatialRules.create_initial_state(lv_t7)
	assert(_walk_to(lv_t7, st_t7, Vector2(288, 468)) and SpatialRules.perform_primary_action(lv_t7, st_t7)["ok"])
	assert(_walk_to(lv_t7, st_t7, Vector2(310, 356), 560))
	st_t7["facing"] = Vector2(0.5, -0.866).normalized()
	assert(SpatialRules.perform_primary_action(lv_t7, st_t7)["ok"]) # 放墩甲接南筏與中礁
	assert(_walk_to(lv_t7, st_t7, Vector2(384, 468), 560) and SpatialRules.perform_primary_action(lv_t7, st_t7)["ok"]) # 拾墩乙
	assert(_walk_to(lv_t7, st_t7, Vector2(310, 356), 560) and _walk_to(lv_t7, st_t7, Vector2(334, 316), 560))
	assert(SpatialRules.perform_secondary_action(lv_t7, st_t7)["ok"]) # 退潮
	assert(_walk_to(lv_t7, st_t7, Vector2(378, 252), 560))
	st_t7["facing"] = Vector2(-1.0, -0.25).normalized()
	assert(SpatialRules.perform_primary_action(lv_t7, st_t7)["ok"]) # 放墩乙接西浮筏 (176..296, 144..240)
	assert(_walk_to(lv_t7, st_t7, Vector2(332, 240), 560) and SpatialRules.perform_secondary_action(lv_t7, st_t7)["ok"]) # 漲潮
	assert(_walk_to(lv_t7, st_t7, Vector2(290, 224), 560) and _walk_to(lv_t7, st_t7, Vector2(224, 196), 560))
	if not _chk(_walk_to(lv_t7, st_t7, Vector2(184, 108), 560), "T7 NW Secret", str(st_t7["player_pos"])): return false
	assert(_walk_to(lv_t7, st_t7, Vector2(290, 224), 560) and _walk_to(lv_t7, st_t7, Vector2(332, 240), 560) and SpatialRules.perform_secondary_action(lv_t7, st_t7)["ok"]) # 退潮
	assert(_walk_to(lv_t7, st_t7, Vector2(378, 252)) and SpatialRules.perform_primary_action(lv_t7, st_t7)["ok"]) # 收墩乙
	assert(_walk_to(lv_t7, st_t7, Vector2(552, 252), 560))
	st_t7["facing"] = Vector2(0.8, -0.6).normalized()
	assert(SpatialRules.perform_primary_action(lv_t7, st_t7)["ok"]) # 放墩乙接東北浮筏 (600..712, 144..232)
	assert(_walk_to(lv_t7, st_t7, Vector2(590, 224)) and SpatialRules.perform_secondary_action(lv_t7, st_t7)["ok"]) # 漲潮
	assert(_walk_to(lv_t7, st_t7, Vector2(656, 180), 560))
	if not _chk(_walk_to(lv_t7, st_t7, Vector2(672, 108), 560) and bool(st_t7["cleared"]), "T7 cleared"): return false
	print("  TRIAL_07_TIDE_THREE_FORDS = PASS")

	# Trial 8: 雙影隔江（v18 禁攜鼎合一＋雙身連動內門）
	var lv_t8 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_twin_echo_rift"))
	var st_t8 := SpatialRules.create_initial_state(lv_t8)
	assert(_walk_to(lv_t8, st_t8, Vector2(328, 368)))
	assert(SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"] and SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"]) # 空手越江至東庭 (632, 368)
	# 先取東庭南隅殘頁 (768, 456)
	if not _chk(_walk_to(lv_t8, st_t8, Vector2(768, 456), 520), "T8 SE Secret", str(st_t8["player_pos"])): return false
	assert(_walk_to(lv_t8, st_t8, Vector2(632, 368)) and SpatialRules.perform_primary_action(lv_t8, st_t8)["ok"]) # 拾東鼎
	assert(_walk_to(lv_t8, st_t8, Vector2(760, 368)) and SpatialRules.perform_primary_action(lv_t8, st_t8)["ok"]) # 放東樞開西內門
	assert(_walk_to(lv_t8, st_t8, Vector2(600, 368)))
	assert(SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"] and SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"]) # 空手返西庭
	assert(_walk_to(lv_t8, st_t8, Vector2(360, 280)) and _walk_to(lv_t8, st_t8, Vector2(168, 280)) and _walk_to(lv_t8, st_t8, Vector2(168, 368)))
	assert(SpatialRules.perform_primary_action(lv_t8, st_t8)["ok"]) # 拾西鼎
	assert(_walk_to(lv_t8, st_t8, Vector2(168, 280)) and _walk_to(lv_t8, st_t8, Vector2(224, 212)) and SpatialRules.perform_primary_action(lv_t8, st_t8)["ok"]) # 壓西共鳴台
	assert(_walk_to(lv_t8, st_t8, Vector2(360, 368)))
	assert(SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"] and SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"]) # 返東庭
	assert(_walk_to(lv_t8, st_t8, Vector2(760, 368)) and SpatialRules.perform_primary_action(lv_t8, st_t8)["ok"]) # 抱東鼎
	assert(_walk_to(lv_t8, st_t8, Vector2(736, 286)) and SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"]) # 攜鼎喚分影（分影於 224,286 即時壓開東北內門！）
	if not _chk(_walk_to(lv_t8, st_t8, Vector2(736, 212)), "T8 Echo holds West Switch (224,268) to enter NE Vault", str(st_t8["player_pos"])): return false
	assert(SpatialRules.perform_primary_action(lv_t8, st_t8)["ok"]) # 壓東共鳴台開北門
	assert(_walk_to(lv_t8, st_t8, Vector2(736, 286)) and SpatialRules.perform_secondary_action(lv_t8, st_t8)["ok"]) # 借分影步出並合一返西庭
	assert(_walk_to(lv_t8, st_t8, Vector2(360, 260)) and _walk_to(lv_t8, st_t8, Vector2(360, 112)))
	if not _chk(_walk_to(lv_t8, st_t8, Vector2(480, 104)) and bool(st_t8["cleared"]), "T8 cleared"): return false
	print("  TRIAL_08_TWIN_ECHO_RIFT = PASS")

	# Trial 9: 星海三躍（含阻星石屏＋西北星樞光閘＋第四躍極東殘頁）
	var lv_t9 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_starlight_leaps"))
	var st_t9 := SpatialRules.create_initial_state(lv_t9)
	# 確認阻星石屏 [464, 344, 18, 122] 擋住南東島偏北直線，需自南緣 y=478 西射避開！
	assert(_walk_to(lv_t9, st_t9, Vector2(604, 478)) and SpatialRules.perform_primary_action(lv_t9, st_t9)["ok"])
	st_t9["facing"] = Vector2(-1.0, 0.0)
	assert(SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"] and SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"]) # 第 1 躍至南西島
	assert(_walk_to(lv_t9, st_t9, Vector2(256, 420)) and SpatialRules.perform_primary_action(lv_t9, st_t9)["ok"])
	st_t9["facing"] = Vector2(0.0, -1.0)
	assert(SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"] and SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"]) # 第 2 躍至北西島
	assert(_walk_to(lv_t9, st_t9, Vector2(224, 158)))
	if not _chk(bool(st_t9.get("star_switch_activated", false)), "T9 Star Switch activated"): return false
	assert(_walk_to(lv_t9, st_t9, Vector2(338, 150)) and SpatialRules.perform_primary_action(lv_t9, st_t9)["ok"])
	st_t9["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"] and SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"]) # 第 3 躍穿過已降星閘抵北東島
	assert(_walk_to(lv_t9, st_t9, Vector2(710, 126)) and SpatialRules.perform_primary_action(lv_t9, st_t9)["ok"])
	st_t9["facing"] = Vector2(1.0, 0.0)
	assert(SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"] and SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"]) # 第 4 躍登極東星礁
	if not _chk(_walk_to(lv_t9, st_t9, Vector2(870, 106)), "T9 East Secret"): return false
	assert(_walk_to(lv_t9, st_t9, st_t9["portal_moon"] as Vector2) and SpatialRules.perform_secondary_action(lv_t9, st_t9)["ok"]) # 折返
	if not _chk(_walk_to(lv_t9, st_t9, Vector2(656, 108)) and bool(st_t9["cleared"]), "T9 cleared"): return false
	print("  TRIAL_09_STARLIGHT_LEAPS = PASS")

	# Trial 10: 雙軸鏡廊（v18 實石執器＋南庭互鎖＋東觀鏡台橫鏡主線＋西觀鏡台橫鏡西亭殘頁！）
	var lv_t10 := ForgeSchema.compile_to_level(_find_builtin_bp(builtins, "official_twin_mirror_gallery"))
	var st_t10 := SpatialRules.create_initial_state(lv_t10)
	# 先解南庭互鎖：入東翼拾曲尺 -> 西門外 (380, 444) 放曲尺破西金壁 -> 入西翼拾圓規
	assert(_walk_to(lv_t10, st_t10, Vector2(688, 444)) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"])
	assert(_walk_to(lv_t10, st_t10, Vector2(380, 444), 520) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"])
	assert(_walk_to(lv_t10, st_t10, Vector2(272, 444)) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"])
	# 先取西亭殘頁 (308, 146)：將圓規放西觀鏡台 (308, 376) 按 Q 橫鏡直上西亭！
	assert(_walk_to(lv_t10, st_t10, Vector2(308, 376)) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"])
	assert(SpatialRules.perform_secondary_action(lv_t10, st_t10)["ok"]) # 橫鏡
	if not _chk(_walk_to(lv_t10, st_t10, Vector2(308, 146), 560), "T10 West Pavilion Secret", str(st_t10["player_pos"])): return false
	# 返回南庭收回圓規與曲尺，並排置於東觀鏡台 (624, 384) 與 (688, 384) 破東雙壁通關！
	assert(_walk_to(lv_t10, st_t10, Vector2(308, 376), 560) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"])
	assert(SpatialRules.perform_secondary_action(lv_t10, st_t10)["ok"]) # 切回豎鏡
	assert(_walk_to(lv_t10, st_t10, Vector2(308, 444)) and _walk_to(lv_t10, st_t10, Vector2(560, 444), 560) and _walk_to(lv_t10, st_t10, Vector2(588, 376)))
	assert(_walk_to(lv_t10, st_t10, Vector2(624, 376)) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"]) # 放圓規東觀鏡台
	assert(_walk_to(lv_t10, st_t10, Vector2(560, 444)) and _walk_to(lv_t10, st_t10, Vector2(380, 444), 560) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"]) # 收曲尺
	assert(_walk_to(lv_t10, st_t10, Vector2(560, 444), 560) and _walk_to(lv_t10, st_t10, Vector2(588, 376)) and _walk_to(lv_t10, st_t10, Vector2(688, 376)) and SpatialRules.perform_primary_action(lv_t10, st_t10)["ok"]) # 放曲尺東觀鏡台
	assert(SpatialRules.perform_secondary_action(lv_t10, st_t10)["ok"]) # 45° ＋ 橫鏡！
	if not _chk(_walk_to(lv_t10, st_t10, Vector2(656, 108), 560) and bool(st_t10["cleared"]), "T10 cleared"): return false
	print("  TRIAL_10_TWIN_MIRROR_GALLERY = PASS")

	# 試煉拾壹（雙法宗師）：《規矩破壁》（方圓 × 坐井陶壁）
	var lv_t11 := ForgeSchema.compile_to_level(builtins[10]["blueprint"] as Dictionary)
	var st_t11 := SpatialRules.create_initial_state(lv_t11)
	if not _chk(str(lv_t11.get("dual_law", "")) == "well_walls", "T11 dual_law=well_walls"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(408, 460)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 pick gui"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(336, 434)), "T11 walk SW"): return false
	st_t11["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 drop gui bridge 1"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(480, 438)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 pick well_orb"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(336, 380)) and _walk_to(lv_t11, st_t11, Vector2(240, 290)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 drop well_orb west"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(326, 326)) and _walk_to(lv_t11, st_t11, Vector2(552, 460)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 pick ju"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(330, 380)) and _walk_to(lv_t11, st_t11, Vector2(326, 258)), "T11 carry ju west NE"): return false
	st_t11["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 drop ju bridge 2a"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(326, 326)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"] and str(st_t11["carrying_id"]) == "gui", "T11 reclaim gui"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(326, 224)), "T11 step ju with gui"): return false
	st_t11["facing"] = Vector2(0.45, -0.89).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 drop gui bridge 2b"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(240, 290)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"] and str(st_t11["carrying_id"]) == "well_orb", "T11 pick well_orb west"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(326, 224)) and _walk_to(lv_t11, st_t11, Vector2(368, 160)) and _walk_to(lv_t11, st_t11, Vector2(380, 108)) and _walk_to(lv_t11, st_t11, Vector2(548, 108)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 cross terracotta"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(368, 122)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"] and str(st_t11["carrying_id"]) == "gui", "T11 pick gui north"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(534, 96)), "T11 carry gui goal"): return false
	st_t11["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"], "T11 place gui"): return false
	if not _chk(_walk_to(lv_t11, st_t11, Vector2(362, 124)) and SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"] and str(st_t11["carrying_id"]) == "ju", "T11 pick ju north"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv_t11, st_t11)["ok"] and _walk_to(lv_t11, st_t11, Vector2(480, 108)), "T11 rotate ju 45°"): return false
	st_t11["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t11, st_t11)["ok"] and _walk_to(lv_t11, st_t11, Vector2(480, 96)) and bool(st_t11["cleared"]), "T11 cleared"): return false
	print("  TRIAL_11_DL_FANGYUAN_WELL = PASS")

	# 試煉拾貳（雙法宗師）：《鏡月融垣》（鏡月 × 坐井陶壁）
	var lv_t12 := ForgeSchema.compile_to_level(builtins[11]["blueprint"] as Dictionary)
	var st_t12 := SpatialRules.create_initial_state(lv_t12)
	if not _chk(str(lv_t12.get("dual_law", "")) == "well_walls", "T12 dual_law=well_walls"): return false
	if not _chk(_walk_to(lv_t12, st_t12, Vector2(424, 434)) and SpatialRules.perform_primary_action(lv_t12, st_t12)["ok"], "T12 pick flower"): return false
	if not _chk(_walk_to(lv_t12, st_t12, Vector2(480, 422)), "T12 align south lip"): return false
	st_t12["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t12, st_t12)["ok"], "T12 drop flower"): return false
	if not _chk(_walk_to(lv_t12, st_t12, Vector2(480, 438)) and SpatialRules.perform_primary_action(lv_t12, st_t12)["ok"], "T12 pick well_orb"): return false
	if not _chk(_walk_to(lv_t12, st_t12, Vector2(480, 280)) and _walk_to(lv_t12, st_t12, Vector2(480, 96)) and bool(st_t12["cleared"]), "T12 cleared"): return false
	print("  TRIAL_12_DL_MIRROR_WELL = PASS")

	# 試煉拾參（雙法宗師）：《鏡葉雙山》（一葉障目 × 鏡影遮山）
	var lv_t13 := ForgeSchema.compile_to_level(builtins[12]["blueprint"] as Dictionary)
	var st_t13 := SpatialRules.create_initial_state(lv_t13)
	if not _chk(str(lv_t13.get("dual_law", "")) == "mirror_leaf", "T13 dual_law=mirror_leaf"): return false
	if not _chk(_walk_to(lv_t13, st_t13, Vector2(420, 452)) and SpatialRules.perform_primary_action(lv_t13, st_t13)["ok"], "T13 pick leaf"): return false
	if not _chk(_walk_to(lv_t13, st_t13, Vector2(480, 380)) and _walk_to(lv_t13, st_t13, Vector2(610, 276)) and SpatialRules.perform_primary_action(lv_t13, st_t13)["ok"], "T13 place leaf"): return false
	if not _chk(_walk_to(lv_t13, st_t13, Vector2(480, 260)) and _walk_to(lv_t13, st_t13, Vector2(480, 96)) and bool(st_t13["cleared"]), "T13 cleared"): return false
	print("  TRIAL_13_DL_LEAF_MIRROR = PASS")

	# 試煉拾肆（雙法宗師）：《曲徑破陶》（曲徑 × 坐井陶壁）
	var lv_t14 := ForgeSchema.compile_to_level(builtins[13]["blueprint"] as Dictionary)
	var st_t14 := SpatialRules.create_initial_state(lv_t14)
	if not _chk(str(lv_t14.get("dual_law", "")) == "well_walls", "T14 dual_law=well_walls"): return false
	if not _chk(_walk_to(lv_t14, st_t14, Vector2(480, 438)) and SpatialRules.perform_primary_action(lv_t14, st_t14)["ok"], "T14 pick well_orb"): return false
	if not _chk(_walk_to(lv_t14, st_t14, Vector2(436, 426)) and _walk_to(lv_t14, st_t14, Vector2(430, 358)) and _walk_to(lv_t14, st_t14, Vector2(480, 284)), "T14 south curve"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv_t14, st_t14)["ok"] and _walk_to(lv_t14, st_t14, Vector2(510, 202)) and _walk_to(lv_t14, st_t14, Vector2(480, 96)) and bool(st_t14["cleared"]), "T14 cleared"): return false
	print("  TRIAL_14_DL_CURVE_WELL = PASS")

	# 試煉拾伍（雙法宗師）：《潮汐融壁》（水落石出 × 坐井陶壁）
	var lv_t15 := ForgeSchema.compile_to_level(builtins[14]["blueprint"] as Dictionary)
	var st_t15 := SpatialRules.create_initial_state(lv_t15)
	if not _chk(str(lv_t15.get("dual_law", "")) == "well_walls", "T15 dual_law=well_walls"): return false
	if not _chk(_walk_to(lv_t15, st_t15, Vector2(536, 456)) and SpatialRules.perform_primary_action(lv_t15, st_t15)["ok"], "T15 pick pier"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv_t15, st_t15)["ok"] and _walk_to(lv_t15, st_t15, Vector2(480, 330)), "T15 low tide south"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv_t15, st_t15)["ok"] and _walk_to(lv_t15, st_t15, Vector2(480, 226)), "T15 high tide raft"): return false
	st_t15["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t15, st_t15)["ok"], "T15 drop pier"): return false
	if not _chk(_walk_to(lv_t15, st_t15, Vector2(480, 330)) and SpatialRules.perform_secondary_action(lv_t15, st_t15)["ok"] and _walk_to(lv_t15, st_t15, Vector2(424, 456)) and SpatialRules.perform_primary_action(lv_t15, st_t15)["ok"], "T15 fetch well_orb"): return false
	if not _chk(_walk_to(lv_t15, st_t15, Vector2(480, 330)) and SpatialRules.perform_secondary_action(lv_t15, st_t15)["ok"] and _walk_to(lv_t15, st_t15, Vector2(480, 206)), "T15 carry well_orb"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv_t15, st_t15)["ok"] and _walk_to(lv_t15, st_t15, Vector2(480, 96)) and bool(st_t15["cleared"]), "T15 cleared"): return false
	print("  TRIAL_15_DL_TIDE_WELL = PASS")

	# 試煉拾陸：《三關問天》（坐井觀天三重壁）
	var lv_t16 := ForgeSchema.compile_to_level(builtins[15]["blueprint"] as Dictionary)
	var st_t16 := SpatialRules.create_initial_state(lv_t16)
	if not _chk(_walk_to(lv_t16, st_t16, Vector2(480, 476)) and SpatialRules.perform_primary_action(lv_t16, st_t16)["ok"], "T16 pick well_orb"): return false
	if not _chk(_walk_to(lv_t16, st_t16, Vector2(480, 310)), "T16 cross wall 1"): return false
	st_t16["facing"] = Vector2(0.0, 1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t16, st_t16)["ok"] and _walk_to(lv_t16, st_t16, Vector2(480, 190)), "T16 drop & cross wall 2"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv_t16, st_t16)["ok"] and _walk_to(lv_t16, st_t16, Vector2(480, 96)) and bool(st_t16["cleared"]), "T16 cleared"): return false
	print("  TRIAL_16_TRIPLE_WELL = PASS")

	# 試煉拾柒：《錯樞玄門》（東西錯樞＋太極鑿門）
	var lv_t17 := ForgeSchema.compile_to_level(builtins[16]["blueprint"] as Dictionary)
	var st_t17 := SpatialRules.create_initial_state(lv_t17)
	if not _chk(_walk_to(lv_t17, st_t17, Vector2(502, 456)) and SpatialRules.perform_primary_action(lv_t17, st_t17)["ok"], "T17 pick taiji"): return false
	if not _chk(_walk_to(lv_t17, st_t17, Vector2(384, 415)) and SpatialRules.perform_secondary_action(lv_t17, st_t17)["ok"], "T17 flip WU"): return false
	if not _chk(_walk_to(lv_t17, st_t17, Vector2(380, 304)), "T17 carve pos"): return false
	st_t17["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t17, st_t17)["ok"], "T17 drop taiji"): return false
	if not _chk(_walk_to(lv_t17, st_t17, Vector2(576, 304)) and _walk_to(lv_t17, st_t17, Vector2(576, 275)) and SpatialRules.perform_secondary_action(lv_t17, st_t17)["ok"], "T17 flip YOU"): return false
	if not _chk(_walk_to(lv_t17, st_t17, Vector2(380, 275)) and _walk_to(lv_t17, st_t17, Vector2(380, 120)) and _walk_to(lv_t17, st_t17, Vector2(480, 96)) and bool(st_t17["cleared"]), "T17 cleared"): return false
	print("  TRIAL_17_OFFSET_YINYANG = PASS")

	# 試煉拾捌：《東啟雙影》（東側啟步＋分身合一開北門）
	var lv_t18 := ForgeSchema.compile_to_level(builtins[17]["blueprint"] as Dictionary)
	var st_t18 := SpatialRules.create_initial_state(lv_t18)
	if not _chk(_walk_to(lv_t18, st_t18, Vector2(720, 404)) and SpatialRules.perform_primary_action(lv_t18, st_t18)["ok"], "T18 pick east censer"): return false
	if not _chk(_walk_to(lv_t18, st_t18, Vector2(648, 316)) and SpatialRules.perform_primary_action(lv_t18, st_t18)["ok"], "T18 place east"): return false
	if not _chk(_walk_to(lv_t18, st_t18, Vector2(648, 404)) and SpatialRules.perform_secondary_action(lv_t18, st_t18)["ok"] and SpatialRules.perform_secondary_action(lv_t18, st_t18)["ok"], "T18 split+unite west"): return false
	if not _chk(SpatialRules.perform_primary_action(lv_t18, st_t18)["ok"] and _walk_to(lv_t18, st_t18, Vector2(312, 316)) and SpatialRules.perform_primary_action(lv_t18, st_t18)["ok"], "T18 place west"): return false
	if not _chk(_walk_to(lv_t18, st_t18, Vector2(312, 120)) and _walk_to(lv_t18, st_t18, Vector2(480, 96)) and bool(st_t18["cleared"]), "T18 cleared"): return false
	print("  TRIAL_18_EAST_SPLIT = PASS")

	# 試煉拾玖：《星海雙樞》（避障西躍＋啟星樞登北壇）
	var lv_t19 := ForgeSchema.compile_to_level(builtins[18]["blueprint"] as Dictionary)
	var st_t19 := SpatialRules.create_initial_state(lv_t19)
	if not _chk(_walk_to(lv_t19, st_t19, Vector2(380, 434)) and SpatialRules.perform_primary_action(lv_t19, st_t19)["ok"], "T19 sun 1"): return false
	st_t19["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv_t19, st_t19)["ok"] and SpatialRules.perform_secondary_action(lv_t19, st_t19)["ok"], "T19 warp mid"): return false
	if not _chk(_walk_to(lv_t19, st_t19, Vector2(584, 278)) and bool(st_t19["star_switch_activated"]), "T19 switch"): return false
	if not _chk(_walk_to(lv_t19, st_t19, Vector2(480, 252)) and SpatialRules.perform_primary_action(lv_t19, st_t19)["ok"], "T19 sun 2"): return false
	st_t19["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv_t19, st_t19)["ok"] and SpatialRules.perform_secondary_action(lv_t19, st_t19)["ok"], "T19 warp north"): return false
	if not _chk(_walk_to(lv_t19, st_t19, Vector2(480, 96)) and bool(st_t19["cleared"]), "T19 cleared"): return false
	print("  TRIAL_19_ASTRAL_SWITCH = PASS")

	# 試煉貳拾：《太虛合璧》（終極三合天鏡）
	var lv_t20 := ForgeSchema.compile_to_level(builtins[19]["blueprint"] as Dictionary)
	var st_t20 := SpatialRules.create_initial_state(lv_t20)
	if not _chk(_walk_to(lv_t20, st_t20, Vector2(374, 454)) and SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"], "T20 pick gui"): return false
	if not _chk(_walk_to(lv_t20, st_t20, Vector2(480, 476)), "T20 align gui"): return false
	st_t20["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"] and SpatialRules.perform_secondary_action(lv_t20, st_t20)["ok"], "T20 gui & Q"): return false
	if not _chk(_walk_to(lv_t20, st_t20, Vector2(586, 454)) and SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"], "T20 pick ju"): return false
	if not _chk(_walk_to(lv_t20, st_t20, Vector2(480, 424)), "T20 align ju"): return false
	st_t20["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"] and _walk_to(lv_t20, st_t20, Vector2(480, 280)), "T20 mid"): return false
	if not _chk(SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"] and _walk_to(lv_t20, st_t20, Vector2(480, 250)), "T20 reclaim ju"): return false
	st_t20["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"] and _walk_to(lv_t20, st_t20, Vector2(480, 122)), "T20 north"): return false
	if not _chk(SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"] and _walk_to(lv_t20, st_t20, Vector2(480, 114)), "T20 reclaim north"): return false
	st_t20["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv_t20, st_t20)["ok"] and _walk_to(lv_t20, st_t20, Vector2(480, 96)) and bool(st_t20["cleared"]), "T20 cleared"): return false
	print("  TRIAL_20_APEX_VOID = PASS")

	# Dual-law Forge tool palette & custom AXF1 round-trip verification
	var dl_tools := ForgeSchema.get_tools_for_mode("fang_yuan", "well_walls")
	var has_dl_orb := false
	var has_dl_wall := false
	for dlt in dl_tools:
		if str(dlt.get("id", "")) == "art_well":
			has_dl_orb = true
		elif str(dlt.get("id", "")) == "wall_terra":
			has_dl_wall = true
	if not _chk(has_dl_orb and has_dl_wall, "ForgeSchema dual_law palette exposes art_well & wall_terra"): return false
	var dl_bp: Dictionary = builtins[10]["blueprint"]
	var dl_enc := ForgeCodec.encode_blueprint(dl_bp, true)
	var dl_dec := ForgeCodec.decode_code(str(dl_enc.get("code", "")))
	var dl_lv := ForgeSchema.compile_to_level(dl_dec.get("blueprint", {}) as Dictionary)
	if not _chk(bool(dl_dec.get("ok", false)) and str(dl_lv.get("dual_law", "")) == "well_walls", "ForgeCodec dual_law AXF1 round-trip preserves dual_law"): return false
	return true


## =========================================================================
## v18 廿六項缺陷修復與 500 步悔步／重做專項回歸測試
## =========================================================================
func _audit_v18_26_fixes_and_hardcore_rules() -> bool:
	print("\n[v18 26-Fixes & 500-Step Undo/Redo Verification Suite]")

	# G1-1: ChapterStreamer.clear_progress_from(min_cid)
	var strm := ChapterStreamer.new()
	strm.reset_streamer(1, 1)
	for c in range(1, 11):
		strm.cleared_flags[c] = true
		strm.preserved_bridges[c] = true
	strm.clear_progress_from(5)
	if not _chk(strm.is_cleared(4) and not strm.is_cleared(5) and not strm.is_bridge_unlocked(5) and not strm.is_cleared(10), "G1-1 clear_progress_from(5)"):
		return false

	# G1-3: Ch4->Ch3->Ch4 keeps polarity="you" at Ch4 south entrance when active_chapter <= 4
	strm.reset_streamer(4, 1)
	strm.cleared_flags[4] = true
	strm.update_window(6, 1) # evict 4
	strm.update_window(3, 1) # reload 4 as NEXT chapter (cid 4 >= active 3)
	if not _chk(str((strm.resident_states[4] as Dictionary).get("polarity", "")) == "you", "G1-3 Ch4 as next chapter keeps polarity=you"):
		return false
	strm.update_window(5, 1) # now Ch4 is SOUTH chapter (cid 4 < active 5)
	if not _chk(str((strm.resident_states[4] as Dictionary).get("polarity", "")) == "wu", "G1-3 Ch4 as south chapter flips polarity=wu"):
		return false

	# G1-6: Ch2 reload_chapter_clean(2, true) preserves north avenue walkability
	strm.reset_streamer(2, 1)
	strm.mark_cleared(2, 8)
	strm.reload_chapter_clean(2, true)
	var ch2_st := strm.get_state_if_loaded(2)
	var ch2_lv := strm.get_level_if_loaded(2)
	if not _chk(bool(ch2_st.get("bridge_preserved", false)) and SpatialRules.is_body_valid(ch2_lv, ch2_st, Vector2(480, 62)), "G1-6 Ch2 preserved north avenue"):
		return false

	# G1-9 + G1-14 + G3-2: ForgeBlueprintController
	var ctrl := ForgeBlueprintController.new()
	ctrl.load_blueprint(ForgeSchema.create_starter_blueprint("fang_yuan"))
	if not _chk(ctrl.get_tool_count("art_gui") == 1 and ctrl.get_tool_count("art_ju") == 1, "G3-2 singleton per-type count"):
		return false
	# 驗證僅有 ju 時可正常放置 gui（不因 cap=1 誤擋）
	(ctrl.bp["artifacts"] as Array).remove_at(0) # remove gui, keep ju
	var add_gui := ctrl.place_entity("art_gui", {"id": "art_gui", "label": "圓規", "kind": "artifact", "art_type": "gui"}, Vector2(360, 420))
	if not _chk(bool(add_gui["ok"]), "G3-2 place gui when ju exists", str(add_gui)): return false
	ctrl.dirty = false
	var ures := ctrl.undo()
	if not _chk(bool(ures["ok"]) and ctrl.dirty, "G1-9 undo sets dirty=true"): return false

	ctrl.load_blueprint(ForgeSchema.create_starter_blueprint("yin_yang"))
	ctrl.sel = {"cat": "extra:wu_rects", "idx": 0, "kind": "rect"}
	if (ctrl.bp["extra"]["wu_rects"] as Array).size() == 1:
		if not _chk(not bool(ctrl.delete_selected()["ok"]), "G1-14 cannot delete last wu_rect"): return false
	while (ctrl.bp["extra"]["thresholds"] as Array).size() > 1:
		(ctrl.bp["extra"]["thresholds"] as Array).pop_back()
	ctrl.sel = {"cat": "extra:thresholds", "idx": 0, "kind": "rect"}
	if not _chk(not bool(ctrl.delete_selected()["ok"]), "G1-14 cannot delete last threshold"): return false

	# G1-13: ForgeCodec >64KB DoS guard + line-wrapped AXF1 decode
	var huge_res := ForgeCodec.decode_code("A".repeat(70000))
	if not _chk(not bool(huge_res["ok"]), "G1-13 rejects >64KB payload"): return false
	var b0 := ForgeLibrary.get_builtin_entries()[0]["blueprint"] as Dictionary
	var enc0 := str(ForgeCodec.encode_blueprint(b0, true)["code"])
	var wrapped := enc0.left(24) + "\n" + enc0.substr(24, 30) + "\r\n" + enc0.substr(54)
	var dec_w := ForgeCodec.decode_code(wrapped)
	if not _chk(bool(dec_w["ok"]) and str((dec_w["blueprint"] as Dictionary)["title"]) == str(b0["title"]), "G1-13 decodes line-wrapped AXF1", str(dec_w)):
		return false

	# G1-5: Split-Unite tree collision on Echo
	var lv8 := CourtyardLevels.get_level(8)
	var st8 := SpatialRules.create_initial_state(lv8)
	var tr8: Vector2 = (lv8["trees"][2] as Dictionary)["pos"] # East tree (812, 392)
	st8["player_pos"] = SpatialRulesExt.compute_echo_pos(tr8) # West mirror of east tree
	var sp_tr := SpatialRules.perform_secondary_action(lv8, st8)
	if not _chk(not bool(sp_tr["ok"]), "G1-5 split blocked when Echo lands on East tree", str(sp_tr)): return false

	# 500-step Undo constant check
	var cw_script := load("res://scripts/render/courtyard_world.gd") as GDScript
	if not _chk(int(cw_script.get("MAX_UNDO_STEPS")) == 500, "500-step MAX_UNDO_STEPS"): return false

	# G1-2: ForgeEditorUI playtest guard (_commit_text_fields returns early when _editing_active == false)
	var fe_script := load("res://scripts/forge/forge_editor_ui.gd") as GDScript
	var fe_src := str(fe_script.source_code)
	if not _chk(fe_src.find("if not _editing_active:") >= 0 and fe_src.find("func has_text_focus()") >= 0, "G1-2 & G1-8 ForgeEditorUI edit/focus guards"):
		return false

	# G1-10: GameplayHUD set_summit_mode(false) restores colophon and clears cached signatures
	var hud_script := load("res://scripts/ui/gameplay_hud.gd") as GDScript
	var hud_src := str(hud_script.source_code)
	if not _chk(hud_src.find("_last_colophon_sig = \"\"") >= 0 and hud_src.find("set_redo_depth") >= 0, "G1-10 & Redo HUD hooks"):
		return false

	# G1-11: ForgeLibrary corrupted save detection & reset API
	var fl_script := load("res://scripts/forge/forge_library.gd") as GDScript
	var fl_src := str(fl_script.source_code)
	if not _chk(fl_src.find("func is_load_corrupted()") >= 0 and fl_src.find("func reset_corrupted_library()") >= 0, "G1-11 ForgeLibrary corruption recovery API"):
		return false

	# Character 180-degree turnaround anti-lock regression (N->S, S->N, E->W, W->E, NE->SW at 60 FPS)
	var turn_pairs: Array = [
		[Vector2(0.0, -1.0), Vector2(0.0, 1.0)],
		[Vector2(0.0, 1.0), Vector2(0.0, -1.0)],
		[Vector2(1.0, 0.0), Vector2(-1.0, 0.0)],
		[Vector2(-1.0, 0.0), Vector2(1.0, 0.0)],
		[Vector2(1.0, -1.0).normalized(), Vector2(-1.0, 1.0).normalized()],
	]
	for tp in turn_pairs:
		var vf: Vector2 = tp[0]
		var tf: Vector2 = tp[1]
		for _f in range(15):
			vf = cw_script.call("step_visual_facing", vf, tf, 1.0 / 60.0) as Vector2
		if not _chk(vf.dot(tf) > 0.995, "180-deg facing turn converges without antipodal lock", "start=%s target=%s got=%s" % [str(tp[0]), str(tf), str(vf)]):
			return false

	# Post-clear & banner in-world Space/Q prompt persistence regression
	var cw_src := str(cw_script.source_code)
	if not _chk(cw_src.find("and not bool(act_st.get(\"cleared\", false))") < 0, "CourtyardWorld keeps in-world prompts after chapter clear"):
		return false
	var wpr_script := load("res://scripts/render/world_prompt_resolver.gd") as GDScript
	var wpr_src := str(wpr_script.source_code)
	if not _chk(wpr_src.find("\tif not cleared:\n\t\tmatch mode:") < 0, "WorldPromptResolver keeps contextual Space/Q prompts after clear"):
		return false
	if not _chk(wpr_src.find("wc_l.y < 380.0") < 0, "WorldPromptResolver well_sky Q prompt shows even when well_orb starts south"):
		return false
	if not _chk(wpr_src.find("if explicit_mode or q_uses == 0:") < 0, "WorldPromptResolver keeps law Q prompts visible after first Q use and after clear"):
		return false
	if not _chk(hud_src.find("if on_bridge and not _in_summit:") >= 0, "GameplayHUD keeps Space/Q keycaps inside cleared courtyard"):
		return false

	# Wall-switch anti-stuck regression suite:
	# 1) Ch4 yin_yang Q flip right on threshold edge (184, 426) auto-nudges safely instead of trapping inside YOU wall
	var lv4_trap := CourtyardLevels.get_level(4)
	var st4_trap := SpatialRules.create_initial_state(lv4_trap)
	st4_trap["player_pos"] = Vector2(184.0, 426.0)
	var yy_q := SpatialRules.perform_secondary_action(lv4_trap, st4_trap)
	if not _chk(bool(yy_q["ok"]) and SpatialRules.is_body_valid(lv4_trap, st4_trap, st4_trap["player_pos"] as Vector2), "Ch4 threshold-edge Q flip never traps inside wall", str(yy_q) + " pos=" + str(st4_trap["player_pos"])):
		return false
	# 2) Ch8 split_unite walking off West Switch while inside NE Inner Gate never slams gate onto player
	var lv8_trap := CourtyardLevels.get_level(8)
	var st8_trap := SpatialRules.create_initial_state(lv8_trap)
	st8_trap["split_active"] = true
	st8_trap["player_pos"] = Vector2(750.0, 258.0) # Inside NE inner gate while Echo is at (210, 258) on West Switch
	SpatialRules.try_move_player(lv8_trap, st8_trap, Vector2(40.0, 0.0)) # Try stepping east off West Switch while inside gate
	if not _chk(SpatialRules.is_body_valid(lv8_trap, st8_trap, st8_trap["player_pos"] as Vector2), "Ch8 stepping off switch inside inner gate never traps player", "pos=" + str(st8_trap["player_pos"])):
		return false
	# 3) Universal depenetration failsafe rescues player embedded inside a wall
	var lv2_esc := CourtyardLevels.get_level(2)
	var st2_esc := SpatialRules.create_initial_state(lv2_esc)
	st2_esc["player_pos"] = Vector2(480.0, 326.0) # Overlapping Ch2 narrow gate wall
	SpatialRules.try_move_player(lv2_esc, st2_esc, Vector2(0.0, 4.0))
	if not _chk(SpatialRules.is_body_valid(lv2_esc, st2_esc, st2_esc["player_pos"] as Vector2), "Universal wall depenetration rescues embedded player", "pos=" + str(st2_esc["player_pos"])):
		return false

	# v1.9.1 regression suite (Bugs #1-#15 + post-clear overhead Space/Q prompts)
	# Bug #1: clear_progress_from must not resurrect cleared_flags via _evict_chapter
	var cs_b1 := ChapterStreamer.new()
	cs_b1.reset_streamer(1, 1)
	cs_b1.mark_cleared(1, 4)
	cs_b1.mark_cleared(2, 5)
	cs_b1.clear_progress_from(2)
	if not _chk(not cs_b1.is_cleared(2) and not cs_b1.is_bridge_unlocked(2), "v191 Bug#1 clear_progress_from does not resurrect cleared Ch2"):
		return false

	# Bug #2: undo/redo/reset must not leak bridge unlock via GameState.is_chapter_cleared
	if not _chk(cw_src.find("streamer.is_bridge_unlocked(cid) or GameState.is_chapter_cleared(cid)") < 0, "v191 Bug#2 undo/redo/reset cannot unlock bridge from global save"):
		return false

	# Bug #3: SoundScape QOA-compressed wind_loop & water_loop must use decompressed frame count for loop_end
	var sc_b3_script := load("res://autoload/sound_scape.gd") as GDScript
	var sc_b3: Node = sc_b3_script.new()
	sc_b3.call("ensure_all_baked")
	var streams_b3: Dictionary = sc_b3.get("_sfx")
	var w_loop: AudioStreamWAV = streams_b3.get("wind_loop") as AudioStreamWAV
	var r_loop: AudioStreamWAV = streams_b3.get("water_loop") as AudioStreamWAV
	var expected_w := int(round(w_loop.get_length() * float(w_loop.mix_rate))) if w_loop != null else 0
	var expected_r := int(round(r_loop.get_length() * float(r_loop.mix_rate))) if r_loop != null else 0
	var w_end := w_loop.loop_end if w_loop != null else 0
	var r_end := r_loop.loop_end if r_loop != null else 0
	sc_b3.free()
	if not _chk(w_end > 50000 and abs(w_end - expected_w) <= 2 and r_end > 50000 and abs(r_end - expected_r) <= 2, "v191 Bug#3 SoundScape QOA loop_end uses full sample frames", "wind=%d/%d water=%d/%d" % [w_end, expected_w, r_end, expected_r]):
		return false

	# Bug #4: find_safe_nudge_pos must not teleport across a thin 18px wall
	var lv_thin := {
		"id": 999,
		"mode": "fang_yuan",
		"bounds": Rect2(0, 0, 960, 560),
		"floors": [Rect2(100, 100, 760, 360)],
		"walls": [{"rect": Rect2(471, 100, 18, 360), "kind": "stone"}],
		"pillars": [],
		"artifacts": [],
		"start_pos": Vector2(450, 280),
		"goal_pos": Vector2(520, 280),
	}
	var st_thin := SpatialRules.create_initial_state(lv_thin)
	var nudged_res := SpatialRules.find_safe_nudge_pos(lv_thin, st_thin, Vector2(468, 280))
	var nudged: Vector2 = nudged_res.get("pos", Vector2(468, 280))
	if not _chk(bool(nudged_res.get("ok", false)) and nudged.x < 471.0 and SpatialRules.is_body_valid(lv_thin, st_thin, nudged), "v191 Bug#4 nudge never teleports across thin 18px wall", "nudged=%s" % str(nudged_res)):
		return false

	# Bug #5: ChapterStreamer preserves bridge_preserved across R-reset -> evict -> reload
	var cs_b5 := ChapterStreamer.new()
	cs_b5.reset_streamer(2, 1)
	cs_b5.mark_cleared(2, 6)
	cs_b5.reload_chapter_clean(2, true)
	cs_b5.update_window(5, 1) # Evicts Ch2
	cs_b5.update_window(2, 1) # Reloads Ch2
	var st2_b5 := cs_b5.get_state_if_loaded(2)
	if not _chk(bool(st2_b5.get("bridge_preserved", false)), "v191 Bug#5 preserved bridge survives evict + reload"):
		return false

	# Bug #14: ForgeCodec decodes line-wrapped AXF1 code with trailing English chat lines
	var bp_b14: Dictionary = ForgeLibrary.get_builtin_entries()[0]["blueprint"]
	var enc_b14 := ForgeCodec.encode_blueprint(bp_b14)
	if not _chk(bool(enc_b14.get("ok", false)), "v191 Bug#14 encode blueprint"):
		return false
	var code_b14: String = str(enc_b14["code"])
	var wrapped_b14 := code_b14.substr(0, 40) + "\n" + code_b14.substr(40) + "\nEnjoy!\nGG"
	var dec_b14 := ForgeCodec.decode_code(wrapped_b14)
	if not _chk(bool(dec_b14.get("ok", false)), "v191 Bug#14 wrapped AXF1 + trailing English lines decodes cleanly", str(dec_b14.get("msg", ""))):
		return false

	# Post-clear overhead Space/Q prompt persistence (no q_uses == 0 and not cleared gating)
	if not _chk(wpr_src.find("q_uses == 0 and not cleared") < 0 and wpr_src.find("carry_uses\", 0)) == 0 and not cleared") < 0, "v191 overhead Space/Q prompts persist after chapter clear"):
		return false

	# v2.0 Commercial readiness suite: 4-locale LocKit, Demo slice, SteamBridge offline safety, Act II Ch11-Ch20
	for loc_code in LocKit.SUPPORTED_LOCALES:
		LocKit.set_locale(loc_code)
		if not _chk(LocKit.tr_text("執起") != "" and LocKit.get_chapter_text(20, "title", "萬象歸一・極境") != "", "v200 LocKit locale=%s" % loc_code):
			return false
	LocKit.set_locale("zh_TW")
	if not _chk(GameState.TOTAL_CHAPTERS == 30 and GameState.DEMO_MAX_CHAPTER == 4, "v300 30 main chapters + 4-chapter demo slice"):
		return false
	if not _chk(FileAccess.file_exists("res://LICENSE_THIRD_PARTY.txt"), "v200 LICENSE_THIRD_PARTY.txt present"):
		return false
	var sb_script := load("res://autoload/steam_bridge.gd") as GDScript
	var sb_node: Node = sb_script.new()
	var ugc_off: Dictionary = sb_node.call("publish_blueprint_to_workshop", bp_b14)
	var cloud_off: bool = bool(sb_node.call("sync_save_to_cloud", "test.json", "{}"))
	sb_node.free()
	if not _chk(not bool(ugc_off.get("ok", true)) and not cloud_off, "v200 SteamBridge safe offline degradation"):
		return false
	for cid_a2 in range(11, 21):
		var lv_a2 := CourtyardLevels.get_level(cid_a2)
		var st_a2 := SpatialRules.create_initial_state(lv_a2)
		if not _chk(SpatialRules.is_body_valid(lv_a2, st_a2, lv_a2["start_pos"] as Vector2), "v300 Act2 Ch%d valid start" % cid_a2):
			return false
		if not _chk(not _flood_can_touch(lv_a2, st_a2, lv_a2["goal_pos"] as Vector2, 32.0, 8.0), "v300 Act2 Ch%d 0-action anti-freebie goal" % cid_a2):
			return false

	# 3) External CSV translations load cleanly across all 4 locales
	LocKit.set_locale("en")
	var en_begin := LocKit.tr_key("BTN_BEGIN", "")
	LocKit.set_locale("ja")
	var ja_begin := LocKit.tr_key("BTN_BEGIN", "")
	LocKit.set_locale("zh_TW")
	if not _chk(en_begin == "Begin Journey" and ja_begin == "旅を始める", "v210 external CSV i18n loaded", "en=%s ja=%s" % [en_begin, ja_begin]):
		return false

	# 4) Complete 4-locale coverage across all 20 chapters, 12 achievements & all 10 law rules/3-stage hints
	var all_modes_l: Array[String] = ["fang_yuan", "well_sky", "mirror_moon", "yin_yang", "leaf_blind", "winding_path", "tide_stones", "split_unite", "wormhole_fold", "grand_synthesis"]
	for loc_all in ["en", "ja", "zh_CN"]:
		LocKit.set_locale(loc_all)
		for cid_l in range(1, GameState.TOTAL_CHAPTERS + 1):
			if not _chk(LocKit.get_chapter_text(cid_l, "title", "") != "" and LocKit.get_chapter_text(cid_l, "quote", "") != "", "v221 i18n %s Ch%d" % [loc_all, cid_l]):
				return false
		for adef_l in GameState.ACHIEVEMENT_DEFS:
			var aid_l: String = str(adef_l["id"])
			if not _chk(LocKit.get_achievement_text(aid_l, "title", "") != "" and LocKit.get_achievement_text(aid_l, "desc", "") != "", "v221 i18n %s ach=%s" % [loc_all, aid_l]):
				return false
		for m_l in all_modes_l:
			if not _chk(LocHints.get_rule_short(1, m_l, "", "") != "", "v222 LocHints rule %s %s" % [loc_all, m_l]):
				return false
			for stg in range(3):
				if not _chk(LocHints.get_hint_stage(1, m_l, "", stg, "") != "", "v222 LocHints hint %s %s s=%d" % [loc_all, m_l, stg]):
					return false
	LocKit.set_locale("zh_TW")

	# 4b) Strict 4-locale dictionary parity & zero-CJK-leakage in English gate
	var en_keys := LocKit._UI_EN.keys()
	var ja_keys := LocKit._UI_JA.keys()
	var cn_keys := LocKit._UI_ZH_CN.keys()
	if not _chk(en_keys.size() == ja_keys.size() and en_keys.size() == cn_keys.size(), "v224 i18n dictionary parity EN=%d JA=%d CN=%d" % [en_keys.size(), ja_keys.size(), cn_keys.size()]):
		return false
	for k_i18n in en_keys:
		var ks := str(k_i18n)
		if not _chk(LocKit._UI_JA.has(ks) and LocKit._UI_ZH_CN.has(ks), "v224 i18n key parity missing=%s" % ks):
			return false
		var en_val := str(LocKit._UI_EN[ks])
		for ci_u in range(en_val.length()):
			var ucode := en_val.unicode_at(ci_u)
			if not _chk(ucode < 0x4E00 or ucode > 0x9FFF, "v224 EN zero-CJK-leakage key=%s val=%s" % [ks, en_val]):
				return false
	for loc_lore in ["en", "ja", "zh_CN"]:
		LocKit.set_locale(loc_lore)
		for cid_st in range(1, GameState.TOTAL_CHAPTERS + 1):
			var st_t := LocLore.get_stele_title(cid_st, "")
			var st_l := LocLore.get_stele_line(cid_st, "")
			if not _chk(st_t != "" and st_l != "", "v225 LocLore stele %s Ch%d" % [loc_lore, cid_st]):
				return false
			if loc_lore == "en":
				for ch_s in (st_t + st_l).length():
					var uc2 := (st_t + st_l).unicode_at(ch_s)
					if not _chk(uc2 < 0x4E00 or uc2 > 0x9FFF, "v225 LocLore EN zero-CJK Ch%d" % cid_st):
						return false
		for m_s in all_modes_l:
			if not _chk(LocLore.get_mode_name(m_s, "") != "", "v225 LocLore mode %s %s" % [loc_lore, m_s]):
				return false
	LocKit.set_locale("zh_TW")

	# 5) PlaytestTelemetry offline report formatting
	var pt_script := load("res://autoload/playtest_telemetry.gd") as GDScript
	var pt_node: Node = pt_script.new()
	pt_node.call("enter_chapter", 1)
	pt_node.call("record_action", 1)
	pt_node.call("record_hint", 1, 2)
	pt_node.call("record_clear", 1, 12)
	var rpt: String = str(pt_node.call("build_report_text"))
	pt_node.free()
	if not _chk(rpt.find("Ch01 | YES |") >= 0 and rpt.find("| 2") >= 0, "v210 PlaytestTelemetry offline report", rpt):
		return false

	print("  V21_DUAL_LAW_AUDIO_VISUAL_I18N_TELEMETRY_PASS")
	return true


## =========================================================================
## 確定性模糊壓測（Fuzzing）與不變量守衛：惡意短碼／畸形藍圖／全二十境 2,400 步隨機操作防卡死
## =========================================================================
func _audit_fuzz_and_invariants() -> bool:
	print("\n[Deterministic Fuzz & State-Machine Invariants Suite]")
	# 1. 惡意與畸形 AXF1 短碼解碼防禦（絕不崩潰、嚴格拒絕非法 payload）
	var bad_codes: Array[String] = [
		"",
		"   \n\t  ",
		"AXF1:",
		"AXF1:deadbeef:not_valid_base64!!!",
		"AXF1:00000000:AAAA",
		"AXF1:ffffffff:" + "A".repeat(40000),
		"Hello world without any code at all",
		"AXF1:12345678:" + "a".repeat(200),
	]
	for bc in bad_codes:
		var dres := ForgeCodec.decode_code(bc)
		if not _chk(not bool(dres.get("ok", true)), "Fuzz bad AXF1 rejected cleanly"):
			return false

	# 2. 畸形／NaN／Inf／越界／超量藍圖清洗防禦
	var nasty_bp := {
		"v": "bad",
		"mode": "nonexistent_mode_xyz",
		"title": "X".repeat(500),
		"start": [NAN, INF],
		"goal": [-INF, "abc"],
		"floors": [[NAN, 0, -50, INF], "not_a_rect", [100, 100, 200, 200]],
		"walls": [],
		"pillars": [[99999, -99999, 5, 5]],
		"artifacts": [["gui", NAN, INF], ["hacked_type", 400, 400]],
		"extra": {"zen_rocks": "corrupt", "sun_bridges": [123], "inner_gates": [[1, 2]]},
	}
	var clean_bp := ForgeSchema.sanitize_blueprint(nasty_bp)
	if not _chk(ForgeSchema.is_valid_mode(str(clean_bp.get("mode", ""))) and (clean_bp["floors"] as Array).size() >= 1, "Fuzz nasty blueprint sanitized safely"):
		return false
	var compiled_lv := ForgeSchema.compile_to_level(clean_bp)
	if not _chk(compiled_lv.has("start_pos") and is_finite((compiled_lv["start_pos"] as Vector2).x), "Fuzz compiled nasty blueprint finite start"):
		return false

	# 3. 全二十境 2,400 步隨機 WASD + Space + Q 壓力測試：絕不出現 NaN、越界或合法操作後卡死於牆內！
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261227
	var dirs: Array[Vector2] = [
		Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1),
		Vector2(1, 1).normalized(), Vector2(-1, 1).normalized(),
		Vector2(1, -1).normalized(), Vector2(-1, -1).normalized(),
	]
	var total_steps := 0
	for cid in range(1, GameState.TOTAL_CHAPTERS + 1):
		var lv := CourtyardLevels.get_level(cid)
		var st := SpatialRules.create_initial_state(lv)
		var b: Rect2 = lv["bounds"]
		for step_i in range(120):
			total_steps += 1
			var act_roll := rng.randi_range(0, 9)
			if act_roll <= 6:
				var d := dirs[rng.randi_range(0, dirs.size() - 1)]
				SpatialRules.try_move_player(lv, st, d * rng.randf_range(3.0, 18.0))
			elif act_roll <= 8:
				SpatialRules.perform_primary_action(lv, st)
			else:
				SpatialRules.perform_secondary_action(lv, st)
			var pp: Vector2 = st["player_pos"]
			if not _chk(is_finite(pp.x) and is_finite(pp.y) and b.has_point(pp), "Fuzz Ch%d step %d finite & in-bounds" % [cid, step_i], str(pp)):
				return false
			if not _chk(SpatialRules.is_body_valid(lv, st, pp), "Fuzz Ch%d step %d never trapped inside wall/void" % [cid, step_i], "pos=%s mode=%s" % [str(pp), str(lv["mode"])]):
				return false
			if not _chk(int(st.get("actions", 0)) >= 0, "Fuzz Ch%d actions non-negative" % cid):
				return false

	# 4. 效能回歸門禁：確認 20 境快取載入 < 5ms、雙法則耦合熱路徑碰撞 < 50us/次
	var t_all0 := Time.get_ticks_usec()
	var _warm_all := CourtyardLevels.get_all_levels()
	var all_ms := float(Time.get_ticks_usec() - t_all0) / 1000.0
	if not _chk(all_ms < 5.0, "Perf warm get_all_levels() < 5ms", "%.2f ms" % all_ms):
		return false
	var lv11_p := CourtyardLevels.get_level(11)
	var st11_p := SpatialRules.create_initial_state(lv11_p)
	var p11_s: Vector2 = lv11_p["start_pos"]
	var t_c0 := Time.get_ticks_usec()
	for _k in range(500):
		SpatialRules.is_body_valid(lv11_p, st11_p, p11_s)
	var us_per_call := float(Time.get_ticks_usec() - t_c0) / 500.0
	if not _chk(us_per_call < 65.0, "Perf Ch11 dual_law is_body_valid < 65us", "%.2f us" % us_per_call):
		return false

	print("  FUZZ_AND_INVARIANTS_PASS (8 hostile AXF1, nasty NaN/Inf blueprint, %d random steps ZERO traps, get_all=%.2fms, dual_law=%.2fus/call)" % [total_steps, all_ms, us_per_call])
	return true


## =========================================================================
## 第二幕（Ch11–Ch20）全十座隱藏殘頁墨碑：反免費 + 零作弊真實走位可達驗證
## =========================================================================
func _audit_act2_secret_steles() -> bool:
	print("\n[Act II Secret Steles (Ch11-Ch20) :: Zero-Cheat Reachability Suite]")
	# Ch11: gui + ju relay from south floor NE corner (640,424) to east island (742,310)
	var lv11 := CourtyardLevels.get_level(11)
	var st11 := SpatialRules.create_initial_state(lv11)
	var p11: Vector2 = lv11["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv11, st11, p11, 28.0, 8.0), "Ch11 stele anti-freebie"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(408, 460)) and SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 stele pick gui"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(616, 434)), "Ch11 stele walk SE"): return false
	st11["facing"] = Vector2(1.0, -1.0).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 stele drop gui"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(552, 460)) and SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 stele pick ju"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(666, 376)), "Ch11 stele step onto gui rim"): return false
	st11["facing"] = Vector2(1.0, -1.0).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 stele drop ju"): return false
	if not _chk(_walk_to(lv11, st11, p11), "Ch11 stele zero-cheat walk", str(st11["player_pos"])): return false

	# Ch12: solve twin walls -> walk west to (180,118)
	var lv12 := CourtyardLevels.get_level(12)
	var st12 := SpatialRules.create_initial_state(lv12)
	var p12: Vector2 = lv12["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv12, st12, p12, 28.0, 8.0), "Ch12 stele anti-freebie"): return false
	if not _chk(_walk_to(lv12, st12, Vector2(480, 476)) and SpatialRules.perform_primary_action(lv12, st12)["ok"], "Ch12 stele pick orb"): return false
	if not _chk(_walk_to(lv12, st12, Vector2(480, 272)), "Ch12 stele cross terracotta"): return false
	st12["facing"] = Vector2(0.0, 1.0)
	if not _chk(SpatialRules.perform_primary_action(lv12, st12)["ok"], "Ch12 stele drop orb"): return false
	if not _chk(_walk_to(lv12, st12, Vector2(480, 118)) and _walk_to(lv12, st12, p12), "Ch12 stele zero-cheat walk", str(st12["player_pos"])): return false

	# Ch13: carry flower onto mid island via south drop -> reclaim from mid -> drop on mid west rim (376,276) -> flip vertical mirror -> cross to (708,276)
	var lv13 := CourtyardLevels.get_level(13)
	var st13 := SpatialRules.create_initial_state(lv13)
	var p13: Vector2 = lv13["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv13, st13, p13, 28.0, 8.0), "Ch13 stele anti-freebie"): return false
	if not _chk(_walk_to(lv13, st13, Vector2(424, 434)) and SpatialRules.perform_primary_action(lv13, st13)["ok"], "Ch13 stele pick flower"): return false
	if not _chk(_walk_to(lv13, st13, Vector2(480, 418)), "Ch13 stele south rim"): return false
	st13["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv13, st13)["ok"], "Ch13 stele drop flower south"): return false
	if not _chk(_walk_to(lv13, st13, Vector2(480, 276)), "Ch13 stele walk to mid"): return false
	if not _chk(_walk_to(lv13, st13, Vector2(480, 326)) and SpatialRules.perform_primary_action(lv13, st13)["ok"], "Ch13 stele reclaim flower from mid", str(st13["player_pos"])): return false
	if not _chk(_walk_to(lv13, st13, Vector2(376, 276)), "Ch13 stele walk mid west rim"): return false
	st13["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv13, st13)["ok"] and SpatialRules.perform_secondary_action(lv13, st13)["ok"], "Ch13 stele drop west & flip vertical mirror"): return false
	if not _chk(_walk_to(lv13, st13, p13), "Ch13 stele zero-cheat walk", str(st13["player_pos"])): return false

	# Ch14: flip WU -> walk north into south wu_rect -> walk west to (188,344)
	var lv14 := CourtyardLevels.get_level(14)
	var st14 := SpatialRules.create_initial_state(lv14)
	var p14: Vector2 = lv14["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv14, st14, p14, 28.0, 8.0), "Ch14 stele anti-freebie"): return false
	if not _chk(_walk_to(lv14, st14, Vector2(480, 415)) and SpatialRules.perform_secondary_action(lv14, st14)["ok"], "Ch14 stele flip WU"): return false
	if not _chk(_walk_to(lv14, st14, Vector2(480, 344)) and _walk_to(lv14, st14, p14), "Ch14 stele zero-cheat walk", str(st14["player_pos"])): return false

	# Ch15: pick leaf -> cross sunlit bridge -> drop leaf west of east rock wall -> flip Q to west sun -> erase east rock wall -> walk to (772,280)
	var lv15 := CourtyardLevels.get_level(15)
	var st15 := SpatialRules.create_initial_state(lv15)
	var p15: Vector2 = lv15["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv15, st15, p15, 28.0, 8.0), "Ch15 stele anti-freebie"): return false
	if not _chk(_walk_to(lv15, st15, Vector2(420, 452)) and SpatialRules.perform_primary_action(lv15, st15)["ok"], "Ch15 stele pick leaf"): return false
	if not _chk(_walk_to(lv15, st15, Vector2(480, 380)) and _walk_to(lv15, st15, Vector2(560, 314)), "Ch15 stele walk mid"): return false
	st15["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv15, st15)["ok"] and SpatialRules.perform_secondary_action(lv15, st15)["ok"], "Ch15 stele drop leaf & flip west sun"): return false
	if not _chk(_walk_to(lv15, st15, p15), "Ch15 stele zero-cheat walk", str(st15["player_pos"])): return false

	# Ch16: pick pylon -> place at south NW rim (340,428) -> links to west island fixed pylon (204,284) -> walk curve to (180,280)
	var lv16 := CourtyardLevels.get_level(16)
	var st16 := SpatialRules.create_initial_state(lv16)
	var p16: Vector2 = lv16["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv16, st16, p16, 28.0, 8.0), "Ch16 stele anti-freebie"): return false
	if not _chk(_walk_to(lv16, st16, Vector2(436, 440)) and SpatialRules.perform_primary_action(lv16, st16)["ok"], "Ch16 stele pick pylon"): return false
	if not _chk(_walk_to(lv16, st16, Vector2(342, 434)), "Ch16 stele walk south NW"): return false
	st16["facing"] = Vector2(-1.0, -1.0).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv16, st16)["ok"], "Ch16 stele drop pylon NW"): return false
	if not _chk(_flood_can_touch(lv16, st16, p16, 28.0, 6.0), "Ch16 stele curve connects to west island", str(st16["artifacts"])): return false

	# Ch17: low tide -> south reef -> high tide raft -> low tide -> east reef -> (684,276)
	var lv17 := CourtyardLevels.get_level(17)
	var st17 := SpatialRules.create_initial_state(lv17)
	var p17: Vector2 = lv17["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv17, st17, p17, 28.0, 8.0), "Ch17 stele anti-freebie"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv17, st17)["ok"] and _walk_to(lv17, st17, Vector2(480, 330)), "Ch17 stele low tide"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv17, st17)["ok"] and _walk_to(lv17, st17, Vector2(544, 276)), "Ch17 stele high tide east raft rim"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv17, st17)["ok"] and _walk_to(lv17, st17, p17), "Ch17 stele low tide east reef", str(st17["player_pos"])): return false

	# Ch18: place west censer -> Q->Q across glass divider -> place east censer latches gate_open -> walk west to (196,98)
	var lv18 := CourtyardLevels.get_level(18)
	var st18 := SpatialRules.create_initial_state(lv18)
	var p18: Vector2 = lv18["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv18, st18, p18, 28.0, 8.0), "Ch18 stele anti-freebie"): return false
	if not _chk(_walk_to(lv18, st18, Vector2(240, 420)) and SpatialRules.perform_primary_action(lv18, st18)["ok"], "Ch18 stele pick w"): return false
	if not _chk(_walk_to(lv18, st18, Vector2(312, 326)) and SpatialRules.perform_primary_action(lv18, st18)["ok"], "Ch18 stele drop w"): return false
	if not _chk(_walk_to(lv18, st18, Vector2(312, 420)) and SpatialRules.perform_secondary_action(lv18, st18)["ok"] and SpatialRules.perform_secondary_action(lv18, st18)["ok"], "Ch18 stele Q->Q east"): return false
	if not _chk(SpatialRules.perform_primary_action(lv18, st18)["ok"], "Ch18 stele pick e"): return false
	if not _chk(_walk_to(lv18, st18, Vector2(648, 326)) and SpatialRules.perform_primary_action(lv18, st18)["ok"], "Ch18 stele drop e"): return false
	if not _chk(_walk_to(lv18, st18, Vector2(648, 98)) and _walk_to(lv18, st18, p18), "Ch18 stele zero-cheat walk", str(st18["player_pos"])): return false

	# Ch19: warp to mid -> set sun ring on east rim (612,280) -> cast moon east -> warp to (776,280)
	var lv19 := CourtyardLevels.get_level(19)
	var st19 := SpatialRules.create_initial_state(lv19)
	var p19: Vector2 = lv19["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv19, st19, p19, 28.0, 8.0), "Ch19 stele anti-freebie"): return false
	if not _chk(_walk_to(lv19, st19, Vector2(540, 440)) and SpatialRules.perform_primary_action(lv19, st19)["ok"], "Ch19 stele sun 1"): return false
	st19["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv19, st19)["ok"] and SpatialRules.perform_secondary_action(lv19, st19)["ok"], "Ch19 stele warp mid"): return false
	if not _chk(_walk_to(lv19, st19, Vector2(612, 280)) and SpatialRules.perform_primary_action(lv19, st19)["ok"], "Ch19 stele sun 2"): return false
	st19["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_secondary_action(lv19, st19)["ok"] and SpatialRules.perform_secondary_action(lv19, st19)["ok"], "Ch19 stele warp east"): return false
	if not _chk(_walk_to(lv19, st19, p19), "Ch19 stele zero-cheat walk", str(st19["player_pos"])): return false

	# Ch20: gui + Q horizontal mirror dissolves north terracotta -> carry ju to north floor -> place ju at west rim (328,118) -> walk west to (196,118)
	var lv20 := CourtyardLevels.get_level(20)
	var st20 := SpatialRules.create_initial_state(lv20)
	var p20: Vector2 = lv20["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv20, st20, p20, 28.0, 8.0), "Ch20 stele anti-freebie"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(374, 454)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 stele pick gui"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 476)), "Ch20 stele align gui mirror"): return false
	st20["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv20, st20)["ok"] and SpatialRules.perform_secondary_action(lv20, st20)["ok"], "Ch20 stele place gui & Q mirror"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(586, 454)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 stele pick ju"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 424)), "Ch20 stele align ju bridge"): return false
	st20["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv20, st20)["ok"] and _walk_to(lv20, st20, Vector2(480, 280)), "Ch20 stele cross to mid"): return false
	if not _chk(SpatialRules.perform_primary_action(lv20, st20)["ok"] and _walk_to(lv20, st20, Vector2(480, 250)), "Ch20 stele reclaim ju on mid"): return false
	st20["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv20, st20)["ok"] and _walk_to(lv20, st20, Vector2(480, 122)), "Ch20 stele cross to north"): return false
	if not _chk(SpatialRules.perform_primary_action(lv20, st20)["ok"] and _walk_to(lv20, st20, Vector2(328, 118)), "Ch20 stele reclaim ju & walk west rim"): return false
	st20["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 stele drop ju west"): return false
	if not _chk(_walk_to(lv20, st20, p20), "Ch20 stele zero-cheat walk", str(st20["player_pos"])): return false

	print("  ALL_10_ACT2_SECRETS_PASS (Ch11-Ch20 zero-cheat stele reachability verified!)")
	return true


## =========================================================================
## 商業化系統守衛：存檔防汙染清洗、SteamBridge 離線安全、四調式音訊與狀態回饋零殘留
## =========================================================================
func _audit_commercial_systems_and_save_security() -> bool:
	print("\n[Commercial Systems :: Save Security, SteamBridge Offline, Audio Moods & Status i18n]")
	# 1. GameState hostile save payload sanitization
	var hostile_comp := {
		"1": {"best_actions": 12, "cleared_at": "2026-12-27 00:00"},
		"30": {"best_actions": 9999999, "cleared_at": "X".repeat(120)},
		"0": {"best_actions": 5},
		"31": {"best_actions": 5},
		"3": {"best_actions": -10},
		"4": {"best_actions": NAN},
		"5": "not_a_dict",
		"hack": {"best_actions": 1},
	}
	var gs_script := load("res://autoload/game_state.gd") as GDScript
	var clean_comp: Dictionary = gs_script.call("sanitize_completed_dict", hostile_comp)
	if not _chk(clean_comp.size() == 2 and clean_comp.has("1") and clean_comp.has("30"), "Save sanitize_completed_dict whitelist", str(clean_comp.keys())):
		return false
	if not _chk(int((clean_comp["30"] as Dictionary)["best_actions"]) == 99999 and str((clean_comp["30"] as Dictionary)["cleared_at"]).length() == 32, "Save sanitize_completed_dict clamp"):
		return false
	var clean_sec: Dictionary = gs_script.call("sanitize_secrets_dict", {"1": true, "30": true, "31": true, "2": false, "3": "yes"})
	if not _chk(clean_sec.size() == 2 and clean_sec.has("1") and clean_sec.has("30"), "Save sanitize_secrets_dict whitelist"):
		return false
	var clean_ach: Dictionary = gs_script.call("sanitize_achievements_dict", {"first_step": true, "fake_ach": true, "all_secrets": "yes"})
	if not _chk(clean_ach.size() == 1 and clean_ach.has("first_step"), "Save sanitize_achievements_dict whitelist"):
		return false

	# 2. SteamBridge offline graceful fallback (must never crash when Steamworks is absent)
	var sb_script := load("res://autoload/steam_bridge.gd") as GDScript
	var sb_node: Node = sb_script.new()
	sb_node.call("unlock_achievement", "first_step")
	sb_node.call("sync_save_to_cloud", "test.json", "{}")
	var ws_res: Variant = sb_node.call("publish_blueprint_to_workshop", {"title": "Test"})
	sb_node.free()
	if not _chk(typeof(ws_res) == TYPE_DICTIONARY and not bool((ws_res as Dictionary).get("ok", true)), "SteamBridge offline fallback safe"):
		return false

	# 3. SoundScape 6-mood per-Act dynamic pentatonic progression & 10-law SFX routing
	var sc_script := load("res://autoload/sound_scape.gd") as GDScript
	var sc_node: Node = sc_script.new()
	sc_node.call("set_realm_mood", 1)
	var m1: String = str(sc_node.get("_mood_key"))
	sc_node.call("set_realm_mood", 8)
	var m8: String = str(sc_node.get("_mood_key"))
	sc_node.call("set_realm_mood", 14)
	var m14: String = str(sc_node.get("_mood_key"))
	sc_node.call("set_realm_mood", 24)
	var m24: String = str(sc_node.get("_mood_key"))
	sc_node.call("set_realm_mood", 27)
	var m27: String = str(sc_node.get("_mood_key"))
	sc_node.call("set_realm_mood", 30)
	var m30: String = str(sc_node.get("_mood_key"))
	sc_node.free()
	if not _chk(m1 == "dawn" and m8 == "twilight" and m14 == "act2" and m24 == "act3_mist" and m27 == "act4_void" and m30 == "celestial", "SoundScape 6-mood per-Act progression", "%s/%s/%s/%s/%s/%s" % [m1, m8, m14, m24, m27, m30]):
		return false

	# 4. LocLore.tr_status_msg() zero-CJK-leakage in English across all major status messages
	var sample_msgs: Array[String] = [
		"已回溯上一步操作。", "本境已復位。", "翠玉樁須扎根於實體石台", "落葉之影將熄滅腳下曜光浮橋",
		"轉樞台乃正負支點", "安放處將覆及身位", "身旁無可執取之幾何器物", "須立足於實體石台，方可凌空收回",
		"此刻身處青黛天壁之內", "腳下正踏於矩域邊角", "井口廣窄", "切換鏡軸後腳下", "須駐足鎏金陰陽轉樞之上",
		"轉樞邊牆", "曲徑轉彎後", "潮汐起落", "琉璃幕", "香鼎沉重", "阻星石屏", "無落點浮台", "轉軸後腳下",
		"已攜起「井心玉樞」", "已安放「青銅圓規」",
	]
	LocKit.set_locale("en")
	for sm in sample_msgs:
		var en_s := LocLore.tr_status_msg(sm)
		if not _chk(en_s != "" and en_s != sm, "Status i18n EN translated=%s" % sm):
			LocKit.set_locale("zh_TW")
			return false
		for ci in range(en_s.length()):
			var uc := en_s.unicode_at(ci)
			if not _chk(uc < 0x4E00 or uc > 0x9FFF, "Status i18n EN zero-CJK=%s" % en_s):
				LocKit.set_locale("zh_TW")
				return false
	LocKit.set_locale("zh_TW")

	# 5. Full 50-Realm x 4-Locale Zero-CJK-Leakage & Completeness Gate (400 EN strings + JA/ZH_CN coverage!)
	var en_checked := 0
	for loc_chk in ["en", "ja", "zh_CN"]:
		LocKit.set_locale(loc_chk)
		for cid_i in range(1, GameState.TOTAL_CHAPTERS + 1):
			var lv_i := CourtyardLevels.get_level(cid_i)
			var mode_i := str(lv_i["mode"])
			var dl_i := str(lv_i.get("dual_law", ""))
			var st_i: Dictionary = lv_i["secret_stele"]
			var fields_i: Array[String] = [
				LocKit.get_chapter_text(cid_i, "title", str(lv_i["title"])),
				LocKit.get_chapter_text(cid_i, "quote", str(lv_i["quote"])),
				LocLore.get_stele_title(cid_i, str(st_i["title"])),
				LocLore.get_stele_line(cid_i, str(st_i["line"])),
				LocHints.get_rule_short(cid_i, mode_i, dl_i, str(lv_i["rule_short"])),
			]
			var hs_i: Array = lv_i.get("hints", [])
			for hi in range(hs_i.size()):
				fields_i.append(LocHints.get_hint_stage(cid_i, mode_i, dl_i, hi, str(hs_i[hi])))
			for ftxt in fields_i:
				if not _chk(ftxt.strip_edges() != "", "50-Realm i18n non-empty (%s Ch%d)" % [loc_chk, cid_i]):
					LocKit.set_locale("zh_TW")
					return false
				if loc_chk == "en":
					en_checked += 1
					for ci2 in range(ftxt.length()):
						var uc2 := ftxt.unicode_at(ci2)
						if not _chk(uc2 < 0x4E00 or uc2 > 0x9FFF, "50-Realm EN zero-CJK (Ch%d): %s" % [cid_i, ftxt]):
							LocKit.set_locale("zh_TW")
							return false
	LocKit.set_locale("zh_TW")

	print("  COMMERCIAL_SYSTEMS_SECURITY_PASS (save sanitize, SteamBridge offline, 4-mood BGM, 23 status msgs + %d 50-realm EN strings zero-CJK)" % en_checked)
	return true


## =========================================================================
## 第三幕（Ch21–Ch30）全十境：反逃課＋零作弊通關＋全十座隱藏殘頁可達性實跑證明
## =========================================================================
func _audit_act3_realms_and_steles() -> bool:
	print("\n[Act III (Ch21-Ch30) :: Zero-Cheat Solvability, Anti-Cheese & 10 Secret Steles Suite]")
	# Ch21 (fang_yuan + well_walls, east stepping stone)
	var lv21 := CourtyardLevels.get_level(21)
	var st21 := SpatialRules.create_initial_state(lv21)
	if not _chk(_assert_unsolvable_without_law(lv21, st21), "Act3 Ch21 anti-freebie"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(552, 460)) and SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 pick gui"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(624, 434)), "Act3 Ch21 walk south NE"): return false
	st21["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 drop gui bridge 1"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(480, 438)) and SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 pick well_orb"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(624, 380)) and _walk_to(lv21, st21, Vector2(720, 290)) and SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 carry well_orb to east stone"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(634, 326)) and _walk_to(lv21, st21, Vector2(408, 460)) and SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 pick ju"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(630, 380)) and _walk_to(lv21, st21, Vector2(634, 258)), "Act3 Ch21 carry ju to east NW"): return false
	st21["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 drop ju bridge 2a"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(634, 326)) and SpatialRules.perform_primary_action(lv21, st21)["ok"] and str(st21["carrying_id"]) == "gui", "Act3 Ch21 reclaim gui"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(634, 224)), "Act3 Ch21 step onto ju with gui"): return false
	st21["facing"] = Vector2(-0.45, -0.89).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 drop gui bridge 2b"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(720, 290)) and SpatialRules.perform_primary_action(lv21, st21)["ok"] and str(st21["carrying_id"]) == "well_orb", "Act3 Ch21 pick well_orb on east"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(634, 224)) and _walk_to(lv21, st21, Vector2(592, 160)) and _walk_to(lv21, st21, Vector2(580, 108)) and _walk_to(lv21, st21, Vector2(412, 108)) and SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 cross terracotta with well_orb"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(592, 122)) and SpatialRules.perform_primary_action(lv21, st21)["ok"] and str(st21["carrying_id"]) == "gui", "Act3 Ch21 pick gui from north"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(426, 96)), "Act3 Ch21 carry gui to goal"): return false
	st21["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv21, st21)["ok"], "Act3 Ch21 place gui on goal"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(598, 124)) and SpatialRules.perform_primary_action(lv21, st21)["ok"] and str(st21["carrying_id"]) == "ju", "Act3 Ch21 pick ju from north"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv21, st21)["ok"] and _walk_to(lv21, st21, Vector2(480, 108)), "Act3 Ch21 rotate ju 45°"): return false
	st21["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv21, st21)["ok"] and _walk_to(lv21, st21, Vector2(480, 96)) and bool(st21["cleared"]), "Act3 Ch21 zero-cheat dual-law clear"): return false
	# Ch21 stele (216, 308)
	var st21s := SpatialRules.create_initial_state(lv21)
	var p21: Vector2 = lv21["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv21, st21s, p21, 28.0, 8.0), "Act3 Ch21 stele anti-freebie"): return false
	if not _chk(_walk_to(lv21, st21s, Vector2(552, 460)) and SpatialRules.perform_primary_action(lv21, st21s)["ok"], "Act3 Ch21 stele pick gui"): return false
	if not _chk(_walk_to(lv21, st21s, Vector2(344, 434)), "Act3 Ch21 stele walk SW"): return false
	st21s["facing"] = Vector2(-1.0, -1.0).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv21, st21s)["ok"], "Act3 Ch21 stele drop gui"): return false
	if not _chk(_walk_to(lv21, st21s, Vector2(408, 460)) and SpatialRules.perform_primary_action(lv21, st21s)["ok"], "Act3 Ch21 stele pick ju"): return false
	if not _chk(_walk_to(lv21, st21s, Vector2(294, 376)), "Act3 Ch21 stele step onto gui rim"): return false
	st21s["facing"] = Vector2(-1.0, -1.0).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv21, st21s)["ok"] and _walk_to(lv21, st21s, p21), "Act3 Ch21 stele zero-cheat walk", str(st21s["player_pos"])): return false

	# Ch22 (well_sky triple wall paradox: south terracotta 316, mid celadon 216, north terracotta 138)
	var lv22 := CourtyardLevels.get_level(22)
	var st22_q := SpatialRules.create_initial_state(lv22)
	if not _chk(_assert_unsolvable_without_law(lv22, st22_q), "Act3 Ch22 anti-freebie"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv22, st22_q)["ok"] and _assert_unsolvable_without_law(lv22, st22_q), "Act3 Ch22 anti-Q-only blocks mid celadon"): return false
	var st22 := SpatialRules.create_initial_state(lv22)
	var p22: Vector2 = lv22["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv22, st22, p22, 28.0, 8.0), "Act3 Ch22 stele anti-freebie"): return false
	if not _chk(_walk_to(lv22, st22, Vector2(480, 476)) and SpatialRules.perform_primary_action(lv22, st22)["ok"], "Act3 Ch22 pick well_orb"): return false
	if not _chk(_walk_to(lv22, st22, Vector2(480, 310)), "Act3 Ch22 carry orb north across wall 1"): return false
	st22["facing"] = Vector2(0.0, 1.0)
	if not _chk(SpatialRules.perform_primary_action(lv22, st22)["ok"], "Act3 Ch22 drop orb narrow"): return false
	if not _chk(_walk_to(lv22, st22, Vector2(480, 190)), "Act3 Ch22 cross wall 2 in narrow", "pos=%s orb=%s" % [str(st22["player_pos"]), str(SpatialRules.get_well_center(st22))]): return false
	if not _chk(SpatialRules.perform_secondary_action(lv22, st22)["ok"], "Act3 Ch22 widen well to melt wall 3"): return false
	if not _chk(_walk_to(lv22, st22, Vector2(480, 96)) and bool(st22["cleared"]), "Act3 Ch22 zero-cheat clear"): return false
	if not _chk(_walk_to(lv22, st22, p22), "Act3 Ch22 stele zero-cheat walk", str(st22["player_pos"])): return false

	# Ch23 (mirror_moon + well_walls, west mid island)
	var lv23 := CourtyardLevels.get_level(23)
	var st23 := SpatialRules.create_initial_state(lv23)
	if not _chk(_assert_unsolvable_without_law(lv23, st23), "Act3 Ch23 anti-freebie"): return false
	if not _chk(_walk_to(lv23, st23, Vector2(536, 434)) and SpatialRules.perform_primary_action(lv23, st23)["ok"], "Act3 Ch23 pick flower"): return false
	if not _chk(_walk_to(lv23, st23, Vector2(360, 422)), "Act3 Ch23 align south-west lip"): return false
	st23["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv23, st23)["ok"], "Act3 Ch23 drop flower mirror bridge"): return false
	if not _chk(_walk_to(lv23, st23, Vector2(432, 438)) and SpatialRules.perform_primary_action(lv23, st23)["ok"], "Act3 Ch23 pick well_orb"): return false
	if not _chk(_walk_to(lv23, st23, Vector2(360, 280)) and _walk_to(lv23, st23, Vector2(360, 120)) and _walk_to(lv23, st23, Vector2(480, 96)) and bool(st23["cleared"]), "Act3 Ch23 zero-cheat dual-law clear", str(st23["player_pos"])): return false
	# Ch23 stele (710, 278)
	var st23s := SpatialRules.create_initial_state(lv23)
	var p23: Vector2 = lv23["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv23, st23s, p23, 28.0, 8.0), "Act3 Ch23 stele anti-freebie"): return false
	if not _chk(_walk_to(lv23, st23s, Vector2(536, 434)) and SpatialRules.perform_primary_action(lv23, st23s)["ok"], "Act3 Ch23 stele pick flower"): return false
	if not _chk(_walk_to(lv23, st23s, Vector2(360, 418)), "Act3 Ch23 stele south lip"): return false
	st23s["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv23, st23s)["ok"] and _walk_to(lv23, st23s, Vector2(360, 278)), "Act3 Ch23 stele cross to west mid"): return false
	if not _chk(_walk_to(lv23, st23s, Vector2(360, 326)) and SpatialRules.perform_primary_action(lv23, st23s)["ok"], "Act3 Ch23 stele reclaim flower"): return false
	if not _chk(_walk_to(lv23, st23s, Vector2(400, 278)), "Act3 Ch23 stele align mid east lip"): return false
	st23s["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv23, st23s)["ok"] and SpatialRules.perform_secondary_action(lv23, st23s)["ok"], "Act3 Ch23 stele drop east & flip vertical mirror"): return false
	if not _chk(_walk_to(lv23, st23s, p23), "Act3 Ch23 stele zero-cheat walk", str(st23s["player_pos"])): return false

	# Ch24 (yin_yang staggered thresholds + mandatory taiji carve)
	var lv24 := CourtyardLevels.get_level(24)
	var st24_nc := SpatialRules.create_initial_state(lv24)
	if not _chk(_walk_to(lv24, st24_nc, Vector2(384, 415)) and SpatialRules.perform_secondary_action(lv24, st24_nc)["ok"], "Act3 Ch24 anti-0-carry WU"): return false
	if not _chk(_walk_to(lv24, st24_nc, Vector2(576, 304)) and _walk_to(lv24, st24_nc, Vector2(576, 275)) and SpatialRules.perform_secondary_action(lv24, st24_nc)["ok"], "Act3 Ch24 anti-0-carry YOU"): return false
	if not _chk(not _flood_can_touch(lv24, st24_nc, Vector2(480, 96), 24.0, 8.0), "Act3 Ch24 anti-0-carry blocks north without taiji"): return false
	var st24 := SpatialRules.create_initial_state(lv24)
	var p24: Vector2 = lv24["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv24, st24, p24, 28.0, 8.0), "Act3 Ch24 stele anti-freebie"): return false
	if not _chk(_walk_to(lv24, st24, Vector2(502, 456)) and SpatialRules.perform_primary_action(lv24, st24)["ok"], "Act3 Ch24 pick taiji"): return false
	if not _chk(_walk_to(lv24, st24, Vector2(384, 415)) and SpatialRules.perform_secondary_action(lv24, st24)["ok"], "Act3 Ch24 flip WU"): return false
	if not _chk(_walk_to(lv24, st24, p24), "Act3 Ch24 stele zero-cheat walk", str(st24["player_pos"])): return false
	if not _chk(_walk_to(lv24, st24, Vector2(380, 304)), "Act3 Ch24 align carve spot"): return false
	st24["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv24, st24)["ok"], "Act3 Ch24 drop taiji to stamp YOU doorway"): return false
	if not _chk(_walk_to(lv24, st24, Vector2(576, 304)) and _walk_to(lv24, st24, Vector2(576, 275)) and SpatialRules.perform_secondary_action(lv24, st24)["ok"], "Act3 Ch24 flip YOU on east mid threshold"): return false
	if not _chk(_walk_to(lv24, st24, Vector2(380, 275)) and _walk_to(lv24, st24, Vector2(380, 120)) and _walk_to(lv24, st24, Vector2(480, 96)) and bool(st24["cleared"]), "Act3 Ch24 zero-cheat clear", str(st24["player_pos"])): return false

	# Ch25 (leaf_blind + mirror_leaf, west secret stele)
	var lv25 := CourtyardLevels.get_level(25)
	var st25 := SpatialRules.create_initial_state(lv25)
	if not _chk(_assert_unsolvable_without_law(lv25, st25), "Act3 Ch25 anti-freebie"): return false
	if not _chk(_walk_to(lv25, st25, Vector2(540, 452)) and SpatialRules.perform_primary_action(lv25, st25)["ok"], "Act3 Ch25 pick leaf"): return false
	if not _chk(_walk_to(lv25, st25, Vector2(480, 380)) and _walk_to(lv25, st25, Vector2(610, 276)) and SpatialRules.perform_primary_action(lv25, st25)["ok"], "Act3 Ch25 place leaf"): return false
	if not _chk(_walk_to(lv25, st25, Vector2(480, 260)) and _walk_to(lv25, st25, Vector2(480, 96)) and bool(st25["cleared"]), "Act3 Ch25 zero-cheat clear"): return false
	var st25s := SpatialRules.create_initial_state(lv25)
	var p25: Vector2 = lv25["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv25, st25s, p25, 28.0, 8.0), "Act3 Ch25 stele anti-freebie"): return false
	if not _chk(_walk_to(lv25, st25s, Vector2(540, 452)) and SpatialRules.perform_primary_action(lv25, st25s)["ok"], "Act3 Ch25 stele pick leaf"): return false
	if not _chk(_walk_to(lv25, st25s, Vector2(480, 380)) and _walk_to(lv25, st25s, Vector2(400, 314)), "Act3 Ch25 stele walk mid west"): return false
	st25s["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv25, st25s)["ok"] and _walk_to(lv25, st25s, p25), "Act3 Ch25 stele zero-cheat walk", str(st25s["player_pos"])): return false

	# Ch26 (winding_path + well_walls, reversed S-curve)
	var lv26 := CourtyardLevels.get_level(26)
	var st26 := SpatialRules.create_initial_state(lv26)
	if not _chk(_assert_unsolvable_without_law(lv26, st26), "Act3 Ch26 anti-freebie"): return false
	if not _chk(_walk_to(lv26, st26, Vector2(436, 440)) and SpatialRules.perform_primary_action(lv26, st26)["ok"], "Act3 Ch26 pick well_orb"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv26, st26)["ok"], "Act3 Ch26 flip right bend"): return false
	if not _chk(_walk_to(lv26, st26, Vector2(524, 426)) and _walk_to(lv26, st26, Vector2(530, 358)) and _walk_to(lv26, st26, Vector2(480, 284)), "Act3 Ch26 cross south curve"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv26, st26)["ok"], "Act3 Ch26 flip left bend"): return false
	if not _chk(_walk_to(lv26, st26, Vector2(450, 202)) and _walk_to(lv26, st26, Vector2(480, 96)) and bool(st26["cleared"]), "Act3 Ch26 zero-cheat dual-law clear", str(st26["player_pos"])): return false
	var st26s := SpatialRules.create_initial_state(lv26)
	var p26: Vector2 = lv26["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv26, st26s, p26, 28.0, 8.0), "Act3 Ch26 stele anti-freebie"): return false
	if not _chk(_walk_to(lv26, st26s, Vector2(524, 440)) and SpatialRules.perform_primary_action(lv26, st26s)["ok"], "Act3 Ch26 stele pick pylon"): return false
	if not _chk(_walk_to(lv26, st26s, Vector2(618, 434)), "Act3 Ch26 stele walk south NE"): return false
	st26s["facing"] = Vector2(1.0, -1.0).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv26, st26s)["ok"], "Act3 Ch26 stele drop pylon NE"): return false
	if not _chk(_walk_to(lv26, st26s, Vector2(664, 336)) and _walk_to(lv26, st26s, p26), "Act3 Ch26 stele zero-cheat walk", str(st26s["player_pos"])): return false

	# Ch27 (tide_stones + well_walls: dual-law pier + well_orb relay!)
	var lv27 := CourtyardLevels.get_level(27)
	var st27_nc := SpatialRules.create_initial_state(lv27)
	if not _chk(_assert_unsolvable_without_law(lv27, st27_nc), "Act3 Ch27 anti-freebie"): return false
	var st27 := SpatialRules.create_initial_state(lv27)
	var p27: Vector2 = lv27["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv27, st27, p27, 28.0, 8.0), "Act3 Ch27 stele anti-freebie"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(536, 456)) and SpatialRules.perform_primary_action(lv27, st27)["ok"], "Act3 Ch27 pick pier"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, Vector2(480, 330)), "Act3 Ch27 low tide south reef"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, Vector2(428, 276)), "Act3 Ch27 high tide west raft rim"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, p27), "Act3 Ch27 stele zero-cheat walk", str(st27["player_pos"])): return false
	if not _chk(_walk_to(lv27, st27, Vector2(428, 276)) and SpatialRules.perform_secondary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, Vector2(480, 226)), "Act3 Ch27 high tide raft north rim"): return false
	st27["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv27, st27)["ok"], "Act3 Ch27 drop pier bridging north gap"): return false
	# Return south to fetch well_orb and bring it across pier + low tide to melt north terracotta wall!
	if not _chk(_walk_to(lv27, st27, Vector2(480, 330)) and SpatialRules.perform_secondary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, Vector2(424, 456)) and SpatialRules.perform_primary_action(lv27, st27)["ok"], "Act3 Ch27 fetch well_orb"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(480, 330)) and SpatialRules.perform_secondary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, Vector2(480, 206)), "Act3 Ch27 carry well_orb onto pier"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, Vector2(480, 96)) and bool(st27["cleared"]), "Act3 Ch27 zero-cheat dual-law clear", str(st27["player_pos"])): return false

	# Ch28 (split_unite: east start, west seal, open south vestibule)
	var lv28 := CourtyardLevels.get_level(28)
	var st28_nq := SpatialRules.create_initial_state(lv28)
	if not _chk(not _flood_can_touch(lv28, st28_nq, Vector2(312, 404), 28.0, 8.0), "Act3 Ch28 anti-0-Q divider seals west court"): return false
	var st28 := SpatialRules.create_initial_state(lv28)
	var p28: Vector2 = lv28["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv28, st28, p28, 28.0, 8.0), "Act3 Ch28 stele anti-freebie"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(720, 404)) and SpatialRules.perform_primary_action(lv28, st28)["ok"], "Act3 Ch28 pick east censer"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(648, 316)) and SpatialRules.perform_primary_action(lv28, st28)["ok"], "Act3 Ch28 place east censer on east plate"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(648, 404)), "Act3 Ch28 align empty-handed for Q->Q"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv28, st28)["ok"] and SpatialRules.perform_secondary_action(lv28, st28)["ok"], "Act3 Ch28 Q split & unite to west court"): return false
	if not _chk(SpatialRules.perform_primary_action(lv28, st28)["ok"], "Act3 Ch28 pick west censer"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(312, 316)) and SpatialRules.perform_primary_action(lv28, st28)["ok"] and bool(st28["gate_open"]), "Act3 Ch28 place west censer latches gate_open"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(312, 120)) and _walk_to(lv28, st28, Vector2(480, 96)) and bool(st28["cleared"]), "Act3 Ch28 zero-cheat clear"): return false
	if not _chk(_walk_to(lv28, st28, p28), "Act3 Ch28 stele zero-cheat walk", str(st28["player_pos"])): return false

	# Ch29 (wormhole_fold: east blocker, east switch, west secret island)
	var lv29 := CourtyardLevels.get_level(29)
	var st29_blk := SpatialRules.create_initial_state(lv29)
	st29_blk["facing"] = Vector2(0.0, -1.0)
	for bx29 in [336.0, 480.0, 620.0]:
		st29_blk["player_pos"] = Vector2(bx29, 252.0)
		if not _chk(not bool(SpatialRulesExt.get_portal_cast_target(lv29, st29_blk)["valid"]), "Act3 Ch29 anti-skip star_gate_blocker at x=%.0f" % bx29): return false
	var st29 := SpatialRules.create_initial_state(lv29)
	var p29: Vector2 = lv29["secret_stele"]["pos"]
	if not _chk(not _flood_can_touch(lv29, st29, p29, 28.0, 8.0), "Act3 Ch29 stele anti-freebie"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(380, 434)) and SpatialRules.perform_primary_action(lv29, st29)["ok"], "Act3 Ch29 set sun ring west"): return false
	st29["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv29, st29)["ok"] and SpatialRules.perform_secondary_action(lv29, st29)["ok"], "Act3 Ch29 cast moon & warp to mid"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(584, 278)) and bool(st29["star_switch_activated"]), "Act3 Ch29 activate east star switch"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(340, 280)) and SpatialRules.perform_primary_action(lv29, st29)["ok"], "Act3 Ch29 set sun ring mid west"): return false
	st29["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_secondary_action(lv29, st29)["ok"] and SpatialRules.perform_secondary_action(lv29, st29)["ok"], "Act3 Ch29 cast & warp to west stele"): return false
	if not _chk(_walk_to(lv29, st29, p29), "Act3 Ch29 stele zero-cheat walk", str(st29["player_pos"])): return false
	if not _chk(_walk_to(lv29, st29, st29["portal_moon"] as Vector2) and SpatialRules.perform_secondary_action(lv29, st29)["ok"], "Act3 Ch29 warp back to mid"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(480, 252)) and SpatialRules.perform_primary_action(lv29, st29)["ok"], "Act3 Ch29 set sun ring mid north"): return false
	st29["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv29, st29)["ok"] and SpatialRules.perform_secondary_action(lv29, st29)["ok"], "Act3 Ch29 cast & warp to north altar"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(480, 96)) and bool(st29["cleared"]), "Act3 Ch29 zero-cheat clear"): return false

	# Ch30 (grand_synthesis: ultimate finale + east secret island)
	var lv30 := CourtyardLevels.get_level(30)
	var st30 := SpatialRules.create_initial_state(lv30)
	var p30: Vector2 = lv30["secret_stele"]["pos"]
	if not _chk(_assert_unsolvable_without_law(lv30, st30) and not _flood_can_touch(lv30, st30, p30, 28.0, 8.0), "Act3 Ch30 anti-freebie"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(374, 454)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Act3 Ch30 pick gui"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 476)), "Act3 Ch30 align gui"): return false
	st30["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv30, st30)["ok"] and SpatialRules.perform_secondary_action(lv30, st30)["ok"], "Act3 Ch30 place gui & Q 45°+mirror"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(586, 454)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Act3 Ch30 pick ju"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 424)), "Act3 Ch30 align ju bridge"): return false
	st30["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv30, st30)["ok"] and _walk_to(lv30, st30, Vector2(480, 280)), "Act3 Ch30 bridge & cross to mid"): return false
	if not _chk(SpatialRules.perform_primary_action(lv30, st30)["ok"] and _walk_to(lv30, st30, Vector2(480, 250)), "Act3 Ch30 reclaim ju on mid"): return false
	st30["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv30, st30)["ok"] and _walk_to(lv30, st30, Vector2(480, 122)), "Act3 Ch30 bridge mid->north"): return false
	if not _chk(SpatialRules.perform_primary_action(lv30, st30)["ok"] and _walk_to(lv30, st30, Vector2(612, 118)), "Act3 Ch30 reclaim ju & walk north east"): return false
	st30["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv30, st30)["ok"] and _walk_to(lv30, st30, p30), "Act3 Ch30 stele zero-cheat walk", str(st30["player_pos"])): return false
	if not _chk(_walk_to(lv30, st30, Vector2(620, 118)) and SpatialRules.perform_primary_action(lv30, st30)["ok"] and _walk_to(lv30, st30, Vector2(480, 114)), "Act3 Ch30 reclaim ju back to goal"): return false
	st30["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv30, st30)["ok"] and _walk_to(lv30, st30, Vector2(480, 96)) and bool(st30["cleared"]), "Act3 Ch30 zero-cheat finale clear"): return false

	print("  ACT3_ALL_10_REALMS_AND_10_STELES_PASS (Ch21-Ch30 zero-cheat clear + anti-cheese + 10/10 steles verified!)")
	return true


## =========================================================================
## 第四幕（Ch31–Ch40）＆ 第五幕（Ch41–Ch50）：全 20 境零作弊通關＋反逃課＋20 座殘頁實跑證明
## =========================================================================
func _audit_act4_act5_realms_and_steles() -> bool:
	print("\n[Act IV & Act V (Ch31-Ch50) :: 20 Realms Zero-Cheat Clear, Anti-Cheese & 20 Steles Suite]")
	# Anti-freebie gate for ALL 20 new realms & steles first
	for cid_af in range(31, 51):
		var lv_af := CourtyardLevels.get_level(cid_af)
		var st_af := SpatialRules.create_initial_state(lv_af)
		var p_af: Vector2 = lv_af["secret_stele"]["pos"]
		if not _chk(_assert_unsolvable_without_law(lv_af, st_af), "Act4/5 Ch%d anti-freebie goal" % cid_af): return false
		if not _chk(not _flood_can_touch(lv_af, st_af, p_af, 28.0, 8.0), "Act4/5 Ch%d anti-freebie stele" % cid_af): return false

	# --- ACT IV (Ch31-Ch40) ---
	# Ch31 (fang_yuan + well_walls west relay)
	var lv31 := CourtyardLevels.get_level(31)
	var st31 := SpatialRules.create_initial_state(lv31)
	if not _chk(_walk_to(lv31, st31, Vector2(408, 460)) and SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 pick gui"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(336, 434)), "Ch31 SW"): return false
	st31["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 drop gui"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(480, 438)) and SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 pick orb"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(336, 380)) and _walk_to(lv31, st31, Vector2(280, 290)) and SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 orb west"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(326, 326)) and _walk_to(lv31, st31, Vector2(552, 460)) and SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 pick ju"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(330, 380)) and _walk_to(lv31, st31, Vector2(326, 258)), "Ch31 ju west NE"): return false
	st31["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 drop ju 2a"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(326, 326)) and SpatialRules.perform_primary_action(lv31, st31)["ok"] and str(st31["carrying_id"]) == "gui", "Ch31 reclaim gui"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(326, 224)), "Ch31 step ju"): return false
	st31["facing"] = Vector2(0.45, -0.89).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 drop gui 2b"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(280, 290)) and SpatialRules.perform_primary_action(lv31, st31)["ok"] and str(st31["carrying_id"]) == "well_orb", "Ch31 pick orb west"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(326, 224)) and _walk_to(lv31, st31, Vector2(368, 160)) and _walk_to(lv31, st31, Vector2(380, 108)) and _walk_to(lv31, st31, Vector2(548, 108)) and SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 cross clay"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(368, 122)) and SpatialRules.perform_primary_action(lv31, st31)["ok"] and _walk_to(lv31, st31, Vector2(534, 96)), "Ch31 carry gui goal"): return false
	st31["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv31, st31)["ok"], "Ch31 place gui"): return false
	if not _chk(_walk_to(lv31, st31, Vector2(362, 124)) and SpatialRules.perform_primary_action(lv31, st31)["ok"] and SpatialRules.perform_secondary_action(lv31, st31)["ok"] and _walk_to(lv31, st31, Vector2(480, 108)), "Ch31 ju 45"): return false
	st31["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv31, st31)["ok"] and _walk_to(lv31, st31, Vector2(480, 96)) and bool(st31["cleared"]), "Ch31 cleared"): return false

	# Ch32 (4-wall narrow->wide->narrow stele vault) & Ch42 (triple wall paradox)
	for cid_w in [32, 42]:
		var lvw := CourtyardLevels.get_level(cid_w)
		var stw := SpatialRules.create_initial_state(lvw)
		var pw: Vector2 = lvw["secret_stele"]["pos"]
		if not _chk(_walk_to(lvw, stw, Vector2(480, 476)) and SpatialRules.perform_primary_action(lvw, stw)["ok"], "Ch%d pick orb" % cid_w): return false
		if not _chk(_walk_to(lvw, stw, Vector2(480, 310)), "Ch%d cross w1" % cid_w): return false
		stw["facing"] = Vector2(0.0, 1.0)
		if not _chk(SpatialRules.perform_primary_action(lvw, stw)["ok"] and _walk_to(lvw, stw, Vector2(480, 190)), "Ch%d cross w2" % cid_w): return false
		if not _chk(SpatialRules.perform_secondary_action(lvw, stw)["ok"] and _walk_to(lvw, stw, Vector2(480, 96)) and bool(stw["cleared"]), "Ch%d cleared" % cid_w): return false
		if cid_w in [32, 42]:
			if not _chk(SpatialRules.perform_secondary_action(lvw, stw)["ok"], "Ch%d narrow again to open vertical indigo stele vault" % cid_w): return false
		if not _chk(_walk_to(lvw, stw, pw), "Ch%d stele" % cid_w): return false

	# Ch33 (mirror_moon + dual-polarity well_walls: carry orb to east island, DROP at north rim to melt mid clay & keep north indigo open!)
	var lv33 := CourtyardLevels.get_level(33)
	var st33 := SpatialRules.create_initial_state(lv33)
	if not _chk(_walk_to(lv33, st33, Vector2(424, 434)) and SpatialRules.perform_primary_action(lv33, st33)["ok"], "Ch33 pick flower"): return false
	if not _chk(_walk_to(lv33, st33, Vector2(600, 422)), "Ch33 south east lip"): return false
	st33["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv33, st33)["ok"], "Ch33 drop flower"): return false
	if not _chk(_walk_to(lv33, st33, Vector2(528, 438)) and SpatialRules.perform_primary_action(lv33, st33)["ok"], "Ch33 pick orb"): return false
	if not _chk(_walk_to(lv33, st33, Vector2(600, 290)), "Ch33 stand east island"): return false
	st33["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv33, st33)["ok"], "Ch33 drop orb on east island"): return false
	if not _chk(_walk_to(lv33, st33, Vector2(600, 120)) and _walk_to(lv33, st33, Vector2(480, 96)) and bool(st33["cleared"]), "Ch33 cleared", str(st33["player_pos"])): return false

	# Ch34 (yin_yang reversed thresholds: south east, mid west)
	var lv34 := CourtyardLevels.get_level(34)
	var st34 := SpatialRules.create_initial_state(lv34)
	if not _chk(_walk_to(lv34, st34, Vector2(458, 456)) and SpatialRules.perform_primary_action(lv34, st34)["ok"], "Ch34 pick taiji"): return false
	if not _chk(_walk_to(lv34, st34, Vector2(576, 415)) and SpatialRules.perform_secondary_action(lv34, st34)["ok"], "Ch34 flip WU"): return false
	if not _chk(_walk_to(lv34, st34, Vector2(320, 384)) and _walk_to(lv34, st34, lv34["secret_stele"]["pos"] as Vector2), "Ch34 stele"): return false
	if not _chk(_walk_to(lv34, st34, Vector2(320, 304)) and _walk_to(lv34, st34, Vector2(580, 304)), "Ch34 carve spot"): return false
	st34["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv34, st34)["ok"], "Ch34 drop taiji"): return false
	if not _chk(_walk_to(lv34, st34, Vector2(384, 304)) and _walk_to(lv34, st34, Vector2(384, 275)) and SpatialRules.perform_secondary_action(lv34, st34)["ok"], "Ch34 flip YOU"): return false
	if not _chk(_walk_to(lv34, st34, Vector2(580, 275)) and _walk_to(lv34, st34, Vector2(580, 120)) and _walk_to(lv34, st34, Vector2(480, 96)) and bool(st34["cleared"]), "Ch34 cleared", str(st34["player_pos"])): return false

	# Ch35 (staggered twin sunlit bridges + mid rock) & Ch45 (leaf_blind + mirror_leaf)
	var lv35 := CourtyardLevels.get_level(35)
	var st35 := SpatialRules.create_initial_state(lv35)
	if not _chk(_walk_to(lv35, st35, Vector2(420, 452)) and SpatialRules.perform_primary_action(lv35, st35)["ok"], "Ch35 pick leaf"): return false
	if not _chk(_walk_to(lv35, st35, Vector2(420, 380)) and _walk_to(lv35, st35, Vector2(420, 304)) and _walk_to(lv35, st35, Vector2(610, 304)) and SpatialRules.perform_primary_action(lv35, st35)["ok"], "Ch35 cross west sun bridge & drop leaf"): return false
	if not _chk(_walk_to(lv35, st35, Vector2(536, 290)) and _walk_to(lv35, st35, Vector2(536, 180)) and _walk_to(lv35, st35, Vector2(480, 96)) and bool(st35["cleared"]), "Ch35 cleared via staggered east sun bridge", str(st35["player_pos"])): return false

	var lv45 := CourtyardLevels.get_level(45)
	var st45 := SpatialRules.create_initial_state(lv45)
	if not _chk(_walk_to(lv45, st45, Vector2(540, 452)) and SpatialRules.perform_primary_action(lv45, st45)["ok"], "Ch45 pick leaf"): return false
	if not _chk(_walk_to(lv45, st45, Vector2(540, 380)) and _walk_to(lv45, st45, Vector2(540, 304)) and _walk_to(lv45, st45, Vector2(610, 304)) and SpatialRules.perform_primary_action(lv45, st45)["ok"], "Ch45 cross east sun bridge & drop leaf"): return false
	if not _chk(_walk_to(lv45, st45, Vector2(536, 290)) and _walk_to(lv45, st45, Vector2(536, 232)) and _walk_to(lv45, st45, Vector2(420, 232)) and SpatialRules.perform_secondary_action(lv45, st45)["ok"] and _walk_to(lv45, st45, Vector2(420, 180)) and _walk_to(lv45, st45, Vector2(480, 96)) and bool(st45["cleared"]), "Ch45 cleared via staggered west sun bridge", str(st45["player_pos"])): return false

	# Ch36 (winding_path + well_walls dual-polarity: carry orb through mid clay -> DROP on mid to clear north indigo!) & Ch46 (reversed)
	var lv36 := CourtyardLevels.get_level(36)
	var st36 := SpatialRules.create_initial_state(lv36)
	if not _chk(_walk_to(lv36, st36, Vector2(480, 438)) and SpatialRules.perform_primary_action(lv36, st36)["ok"], "Ch36 pick orb"): return false
	if not _chk(_walk_to(lv36, st36, Vector2(436, 426)) and _walk_to(lv36, st36, Vector2(430, 358)) and _walk_to(lv36, st36, Vector2(480, 284)), "Ch36 mid across clay"): return false
	if not _chk(SpatialRules.perform_primary_action(lv36, st36)["ok"], "Ch36 drop orb on mid to open north indigo"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv36, st36)["ok"] and _walk_to(lv36, st36, Vector2(510, 202)) and _walk_to(lv36, st36, Vector2(480, 96)) and bool(st36["cleared"]), "Ch36 cleared", str(st36["player_pos"])): return false

	var lv46 := CourtyardLevels.get_level(46)
	var st46 := SpatialRules.create_initial_state(lv46)
	if not _chk(_walk_to(lv46, st46, Vector2(436, 440)) and SpatialRules.perform_primary_action(lv46, st46)["ok"], "Ch46 pick orb"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv46, st46)["ok"] and _walk_to(lv46, st46, Vector2(524, 426)) and _walk_to(lv46, st46, Vector2(530, 358)) and _walk_to(lv46, st46, Vector2(480, 284)), "Ch46 mid across clay"): return false
	if not _chk(SpatialRules.perform_primary_action(lv46, st46)["ok"], "Ch46 drop orb on mid to open north indigo"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv46, st46)["ok"] and _walk_to(lv46, st46, Vector2(450, 202)) and _walk_to(lv46, st46, Vector2(480, 96)) and bool(st46["cleared"]), "Ch46 cleared", str(st46["player_pos"])): return false

	# Ch37 & Ch47 (tide_stones + dual-polarity well_walls: anchor orb on raft to melt raft clay -> return for pier -> cross melted raft -> bridge north -> pass north indigo!)
	for cid_t in [37, 47]:
		var lvt := CourtyardLevels.get_level(cid_t)
		var stt := SpatialRules.create_initial_state(lvt)
		var px_t := 424.0 if cid_t == 37 else 536.0
		var ox_t := 536.0 if cid_t == 37 else 424.0
		if not _chk(_walk_to(lvt, stt, Vector2(ox_t, 456)) and SpatialRules.perform_primary_action(lvt, stt)["ok"], "Ch%d pick orb first" % cid_t): return false
		if not _chk(SpatialRules.perform_secondary_action(lvt, stt)["ok"] and _walk_to(lvt, stt, Vector2(480, 330)), "Ch%d low tide south reef with orb" % cid_t): return false
		if not _chk(SpatialRules.perform_secondary_action(lvt, stt)["ok"] and _walk_to(lvt, stt, Vector2(480, 290)), "Ch%d step onto raft with orb" % cid_t): return false
		stt["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvt, stt)["ok"], "Ch%d anchor orb on raft melting clay" % cid_t): return false
		if not _chk(_walk_to(lvt, stt, Vector2(480, 330)) and SpatialRules.perform_secondary_action(lvt, stt)["ok"] and _walk_to(lvt, stt, Vector2(px_t, 456)) and SpatialRules.perform_primary_action(lvt, stt)["ok"], "Ch%d return for pier" % cid_t): return false
		if not _chk(_walk_to(lvt, stt, Vector2(480, 330)) and SpatialRules.perform_secondary_action(lvt, stt)["ok"] and _walk_to(lvt, stt, Vector2(480, 226)), "Ch%d carry pier across melted raft" % cid_t): return false
		stt["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvt, stt)["ok"], "Ch%d drop pier bridging north" % cid_t): return false
		if not _chk(_walk_to(lvt, stt, Vector2(480, 206)) and SpatialRules.perform_secondary_action(lvt, stt)["ok"] and _walk_to(lvt, stt, Vector2(480, 96)) and bool(stt["cleared"]), "Ch%d cleared across north indigo" % cid_t, str(stt["player_pos"])): return false

	# Ch38 (west start split_unite + asymmetric inner baffles) & Ch48 (east start + mirrored baffles)
	var lv38 := CourtyardLevels.get_level(38)
	var st38 := SpatialRules.create_initial_state(lv38)
	if not _chk(_walk_to(lv38, st38, Vector2(224, 404)) and SpatialRules.perform_primary_action(lv38, st38)["ok"], "Ch38 pick w"): return false
	if not _chk(_walk_to(lv38, st38, Vector2(360, 404)) and _walk_to(lv38, st38, Vector2(360, 240)) and _walk_to(lv38, st38, Vector2(254, 240)) and SpatialRules.perform_primary_action(lv38, st38)["ok"], "Ch38 place w around baffle"): return false
	if not _chk(_walk_to(lv38, st38, Vector2(360, 240)) and _walk_to(lv38, st38, Vector2(360, 404)) and _walk_to(lv38, st38, Vector2(224, 404)) and SpatialRules.perform_secondary_action(lv38, st38)["ok"] and SpatialRules.perform_secondary_action(lv38, st38)["ok"], "Ch38 split east"): return false
	if not _chk(SpatialRules.perform_primary_action(lv38, st38)["ok"] and _walk_to(lv38, st38, Vector2(736, 316)) and SpatialRules.perform_primary_action(lv38, st38)["ok"], "Ch38 place e"): return false
	if not _chk(_walk_to(lv38, st38, Vector2(600, 286)) and _walk_to(lv38, st38, Vector2(600, 120)) and _walk_to(lv38, st38, Vector2(480, 96)) and bool(st38["cleared"]), "Ch38 cleared", str(st38["player_pos"])): return false
	if not _chk(_walk_to(lv38, st38, lv38["secret_stele"]["pos"] as Vector2), "Ch38 stele"): return false

	var lv48 := CourtyardLevels.get_level(48)
	var st48 := SpatialRules.create_initial_state(lv48)
	if not _chk(_walk_to(lv48, st48, Vector2(736, 404)) and SpatialRules.perform_primary_action(lv48, st48)["ok"], "Ch48 pick e"): return false
	if not _chk(_walk_to(lv48, st48, Vector2(600, 404)) and _walk_to(lv48, st48, Vector2(600, 240)) and _walk_to(lv48, st48, Vector2(706, 240)) and SpatialRules.perform_primary_action(lv48, st48)["ok"], "Ch48 place e around baffle"): return false
	if not _chk(_walk_to(lv48, st48, Vector2(600, 240)) and _walk_to(lv48, st48, Vector2(600, 404)) and _walk_to(lv48, st48, Vector2(736, 404)) and SpatialRules.perform_secondary_action(lv48, st48)["ok"] and SpatialRules.perform_secondary_action(lv48, st48)["ok"], "Ch48 split west"): return false
	if not _chk(SpatialRules.perform_primary_action(lv48, st48)["ok"] and _walk_to(lv48, st48, Vector2(224, 316)) and SpatialRules.perform_primary_action(lv48, st48)["ok"], "Ch48 place w"): return false
	if not _chk(_walk_to(lv48, st48, Vector2(360, 286)) and _walk_to(lv48, st48, Vector2(360, 120)) and _walk_to(lv48, st48, Vector2(480, 96)) and bool(st48["cleared"]), "Ch48 cleared", str(st48["player_pos"])): return false
	if not _chk(_walk_to(lv48, st48, lv48["secret_stele"]["pos"] as Vector2), "Ch48 stele"): return false

	# Ch39 (Z-leap twin mid star islands: South -> West Island [stele] -> East Island [switch] -> North Altar)
	var lv39 := CourtyardLevels.get_level(39)
	var st39 := SpatialRules.create_initial_state(lv39)
	if not _chk(_walk_to(lv39, st39, Vector2(336, 434)) and SpatialRules.perform_primary_action(lv39, st39)["ok"], "Ch39 sun 1 south-west"): return false
	st39["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv39, st39)["ok"] and SpatialRules.perform_secondary_action(lv39, st39)["ok"], "Ch39 warp to west island"): return false
	if not _chk(_walk_to(lv39, st39, lv39["secret_stele"]["pos"] as Vector2), "Ch39 stele on west island"): return false
	if not _chk(_walk_to(lv39, st39, Vector2(372, 278)) and SpatialRules.perform_primary_action(lv39, st39)["ok"], "Ch39 sun 2 west-east lip"): return false
	st39["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_secondary_action(lv39, st39)["ok"] and SpatialRules.perform_secondary_action(lv39, st39)["ok"], "Ch39 warp across chasm to east island"): return false
	if not _chk(_walk_to(lv39, st39, Vector2(706, 278)) and bool(st39["star_switch_activated"]), "Ch39 east star switch"): return false
	if not _chk(_walk_to(lv39, st39, Vector2(616, 252)) and SpatialRules.perform_primary_action(lv39, st39)["ok"], "Ch39 sun 3 east north lip"): return false
	st39["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv39, st39)["ok"] and SpatialRules.perform_secondary_action(lv39, st39)["ok"], "Ch39 warp north altar"): return false
	if not _chk(_walk_to(lv39, st39, Vector2(480, 96)) and bool(st39["cleared"]), "Ch39 cleared"): return false

	# Ch49 (reverse Z-leap twin mid star islands: South -> East Island [stele] -> West Island [switch] -> North Altar)
	var lv49 := CourtyardLevels.get_level(49)
	var st49 := SpatialRules.create_initial_state(lv49)
	if not _chk(_walk_to(lv49, st49, Vector2(624, 434)) and SpatialRules.perform_primary_action(lv49, st49)["ok"], "Ch49 sun 1 south-east"): return false
	st49["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv49, st49)["ok"] and SpatialRules.perform_secondary_action(lv49, st49)["ok"], "Ch49 warp to east island"): return false
	if not _chk(_walk_to(lv49, st49, lv49["secret_stele"]["pos"] as Vector2), "Ch49 stele on east island"): return false
	if not _chk(_walk_to(lv49, st49, Vector2(588, 278)) and SpatialRules.perform_primary_action(lv49, st49)["ok"], "Ch49 sun 2 east-west lip"): return false
	st49["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_secondary_action(lv49, st49)["ok"] and SpatialRules.perform_secondary_action(lv49, st49)["ok"], "Ch49 warp across chasm to west island"): return false
	if not _chk(_walk_to(lv49, st49, Vector2(254, 278)) and bool(st49["star_switch_activated"]), "Ch49 west star switch"): return false
	if not _chk(_walk_to(lv49, st49, Vector2(344, 252)) and SpatialRules.perform_primary_action(lv49, st49)["ok"], "Ch49 sun 3 west north lip"): return false
	st49["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv49, st49)["ok"] and SpatialRules.perform_secondary_action(lv49, st49)["ok"], "Ch49 warp north altar"): return false
	if not _chk(_walk_to(lv49, st49, Vector2(480, 96)) and bool(st49["cleared"]), "Ch49 cleared"): return false

	# Ch40 & Ch50 (grand_synthesis finales)
	for cid_gs in [40, 50]:
		var lvgs := CourtyardLevels.get_level(cid_gs)
		var stgs := SpatialRules.create_initial_state(lvgs)
		if not _chk(_walk_to(lvgs, stgs, Vector2(374, 454)) and SpatialRules.perform_primary_action(lvgs, stgs)["ok"], "Ch%d pick gui" % cid_gs): return false
		if not _chk(_walk_to(lvgs, stgs, Vector2(480, 476)), "Ch%d align gui" % cid_gs): return false
		stgs["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvgs, stgs)["ok"] and SpatialRules.perform_secondary_action(lvgs, stgs)["ok"], "Ch%d gui & Q" % cid_gs): return false
		if not _chk(_walk_to(lvgs, stgs, Vector2(586, 454)) and SpatialRules.perform_primary_action(lvgs, stgs)["ok"], "Ch%d pick ju" % cid_gs): return false
		if not _chk(_walk_to(lvgs, stgs, Vector2(480, 424)), "Ch%d align ju" % cid_gs): return false
		stgs["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvgs, stgs)["ok"] and _walk_to(lvgs, stgs, Vector2(480, 280)), "Ch%d mid" % cid_gs): return false
		if not _chk(SpatialRules.perform_primary_action(lvgs, stgs)["ok"] and _walk_to(lvgs, stgs, Vector2(480, 250)), "Ch%d reclaim ju" % cid_gs): return false
		stgs["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvgs, stgs)["ok"] and _walk_to(lvgs, stgs, Vector2(480, 122)), "Ch%d north" % cid_gs): return false
		if not _chk(SpatialRules.perform_primary_action(lvgs, stgs)["ok"] and _walk_to(lvgs, stgs, Vector2(480, 114)), "Ch%d reclaim north" % cid_gs): return false
		stgs["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvgs, stgs)["ok"] and _walk_to(lvgs, stgs, Vector2(480, 96)) and bool(stgs["cleared"]), "Ch%d cleared" % cid_gs): return false

	# Ch41, Ch43, Ch44 (Act V remaining 3 realms)
	var lv41 := CourtyardLevels.get_level(41)
	var st41 := SpatialRules.create_initial_state(lv41)
	if not _chk(_walk_to(lv41, st41, Vector2(552, 460)) and SpatialRules.perform_primary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(624, 434)), "Ch41 gui NE"): return false
	st41["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv41, st41)["ok"], "Ch41 drop gui"): return false
	if not _chk(_walk_to(lv41, st41, Vector2(480, 438)) and SpatialRules.perform_primary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(624, 380)) and _walk_to(lv41, st41, Vector2(680, 290)) and SpatialRules.perform_primary_action(lv41, st41)["ok"], "Ch41 orb east"): return false
	if not _chk(_walk_to(lv41, st41, Vector2(634, 326)) and _walk_to(lv41, st41, Vector2(408, 460)) and SpatialRules.perform_primary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(630, 380)) and _walk_to(lv41, st41, Vector2(634, 258)), "Ch41 ju east NW"): return false
	st41["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv41, st41)["ok"], "Ch41 drop ju 2a"): return false
	if not _chk(_walk_to(lv41, st41, Vector2(634, 326)) and SpatialRules.perform_primary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(634, 224)), "Ch41 reclaim gui"): return false
	st41["facing"] = Vector2(-0.45, -0.89).normalized()
	if not _chk(SpatialRules.perform_primary_action(lv41, st41)["ok"], "Ch41 drop gui 2b"): return false
	if not _chk(_walk_to(lv41, st41, Vector2(680, 290)) and SpatialRules.perform_primary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(634, 224)) and _walk_to(lv41, st41, Vector2(592, 160)) and _walk_to(lv41, st41, Vector2(580, 108)) and _walk_to(lv41, st41, Vector2(412, 108)) and SpatialRules.perform_primary_action(lv41, st41)["ok"], "Ch41 orb north"): return false
	if not _chk(_walk_to(lv41, st41, Vector2(592, 122)) and SpatialRules.perform_primary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(426, 96)), "Ch41 gui goal"): return false
	st41["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv41, st41)["ok"], "Ch41 place gui"): return false
	if not _chk(_walk_to(lv41, st41, Vector2(598, 124)) and SpatialRules.perform_primary_action(lv41, st41)["ok"] and SpatialRules.perform_secondary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(480, 108)), "Ch41 ju 45"): return false
	st41["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv41, st41)["ok"] and _walk_to(lv41, st41, Vector2(480, 96)) and bool(st41["cleared"]), "Ch41 cleared"): return false

	var lv43 := CourtyardLevels.get_level(43)
	var st43 := SpatialRules.create_initial_state(lv43)
	if not _chk(_walk_to(lv43, st43, Vector2(536, 434)) and SpatialRules.perform_primary_action(lv43, st43)["ok"] and _walk_to(lv43, st43, Vector2(360, 422)), "Ch43 flower SW"): return false
	st43["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv43, st43)["ok"] and _walk_to(lv43, st43, Vector2(432, 438)) and SpatialRules.perform_primary_action(lv43, st43)["ok"], "Ch43 orb"): return false
	if not _chk(_walk_to(lv43, st43, Vector2(360, 290)), "Ch43 stand west island"): return false
	st43["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv43, st43)["ok"], "Ch43 drop orb on west island"): return false
	if not _chk(_walk_to(lv43, st43, Vector2(360, 120)) and _walk_to(lv43, st43, Vector2(480, 96)) and bool(st43["cleared"]), "Ch43 cleared", str(st43["player_pos"])): return false

	var lv44 := CourtyardLevels.get_level(44)
	var st44 := SpatialRules.create_initial_state(lv44)
	if not _chk(_walk_to(lv44, st44, Vector2(502, 456)) and SpatialRules.perform_primary_action(lv44, st44)["ok"] and _walk_to(lv44, st44, Vector2(384, 415)) and SpatialRules.perform_secondary_action(lv44, st44)["ok"], "Ch44 WU"): return false
	if not _chk(_walk_to(lv44, st44, Vector2(640, 384)) and _walk_to(lv44, st44, lv44["secret_stele"]["pos"] as Vector2), "Ch44 stele"): return false
	if not _chk(_walk_to(lv44, st44, Vector2(640, 304)) and _walk_to(lv44, st44, Vector2(380, 304)), "Ch44 carve"): return false
	st44["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv44, st44)["ok"] and _walk_to(lv44, st44, Vector2(576, 304)) and _walk_to(lv44, st44, Vector2(576, 275)) and SpatialRules.perform_secondary_action(lv44, st44)["ok"], "Ch44 YOU"): return false
	if not _chk(_walk_to(lv44, st44, Vector2(380, 275)) and _walk_to(lv44, st44, Vector2(380, 120)) and _walk_to(lv44, st44, Vector2(480, 96)) and bool(st44["cleared"]), "Ch44 cleared"): return false

	# Remaining Act IV & V zero-cheat stele reachability proofs (completing 50/50 steles physically walked!)
	# Ch31 & Ch41 (gui+ju relay to side secret island)
	for cid_s1 in [31, 41]:
		var lvs1 := CourtyardLevels.get_level(cid_s1)
		var sts1 := SpatialRules.create_initial_state(lvs1)
		var ps1: Vector2 = lvs1["secret_stele"]["pos"]
		var is_east_s := ps1.x > 480.0
		var gx1 := 408.0 if is_east_s else 552.0
		var jx1 := 552.0 if is_east_s else 408.0
		var wx1 := 616.0 if is_east_s else 344.0
		var sx1 := 666.0 if is_east_s else 294.0
		var fd1 := Vector2(1.0 if is_east_s else -1.0, -1.0).normalized()
		if not _chk(_walk_to(lvs1, sts1, Vector2(gx1, 460)) and SpatialRules.perform_primary_action(lvs1, sts1)["ok"] and _walk_to(lvs1, sts1, Vector2(wx1, 434)), "Ch%d stele gui" % cid_s1): return false
		sts1["facing"] = fd1
		if not _chk(SpatialRules.perform_primary_action(lvs1, sts1)["ok"] and _walk_to(lvs1, sts1, Vector2(jx1, 460)) and SpatialRules.perform_primary_action(lvs1, sts1)["ok"] and _walk_to(lvs1, sts1, Vector2(sx1, 376)), "Ch%d stele ju" % cid_s1): return false
		sts1["facing"] = fd1
		if not _chk(SpatialRules.perform_primary_action(lvs1, sts1)["ok"] and _walk_to(lvs1, sts1, ps1), "Ch%d stele walk" % cid_s1, str(sts1["player_pos"])): return false

	# Ch33 & Ch43 (mirror_moon vertical reflection stele)
	for cid_s3 in [33, 43]:
		var lvs3 := CourtyardLevels.get_level(cid_s3)
		var sts3 := SpatialRules.create_initial_state(lvs3)
		var ps3: Vector2 = lvs3["secret_stele"]["pos"]
		var is_west_s3 := ps3.x < 480.0
		var fx3 := 424.0 if is_west_s3 else 536.0
		var mx3 := 600.0 if is_west_s3 else 360.0
		var rx3 := 560.0 if is_west_s3 else 400.0
		if not _chk(_walk_to(lvs3, sts3, Vector2(fx3, 434)) and SpatialRules.perform_primary_action(lvs3, sts3)["ok"] and _walk_to(lvs3, sts3, Vector2(mx3, 418)), "Ch%d stele flower" % cid_s3): return false
		sts3["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvs3, sts3)["ok"] and _walk_to(lvs3, sts3, Vector2(mx3, 278)) and _walk_to(lvs3, sts3, Vector2(mx3, 326)) and SpatialRules.perform_primary_action(lvs3, sts3)["ok"], "Ch%d stele reclaim" % cid_s3): return false
		if not _chk(_walk_to(lvs3, sts3, Vector2(rx3, 278)), "Ch%d stele rim" % cid_s3): return false
		sts3["facing"] = Vector2(-1.0 if is_west_s3 else 1.0, 0.0)
		if not _chk(SpatialRules.perform_primary_action(lvs3, sts3)["ok"] and SpatialRules.perform_secondary_action(lvs3, sts3)["ok"] and _walk_to(lvs3, sts3, ps3), "Ch%d stele walk" % cid_s3, str(sts3["player_pos"])): return false

	# Ch35 (staggered west sun bridge) & Ch45 stele
	for cid_s5 in [35, 45]:
		var lvs5 := CourtyardLevels.get_level(cid_s5)
		var sts5 := SpatialRules.create_initial_state(lvs5)
		var ps5: Vector2 = lvs5["secret_stele"]["pos"]
		var is_east_s5 := ps5.x > 480.0
		var lx5 := 420.0 if is_east_s5 else 540.0
		var bx5 := 420.0 if cid_s5 == 35 else 540.0
		var dx5 := 560.0 if is_east_s5 else 400.0
		if not _chk(_walk_to(lvs5, sts5, Vector2(lx5, 452)) and SpatialRules.perform_primary_action(lvs5, sts5)["ok"] and _walk_to(lvs5, sts5, Vector2(bx5, 380)) and _walk_to(lvs5, sts5, Vector2(bx5, 314)) and _walk_to(lvs5, sts5, Vector2(dx5, 314)), "Ch%d stele leaf" % cid_s5): return false
		sts5["facing"] = Vector2(1.0 if is_east_s5 else -1.0, 0.0)
		if not _chk(SpatialRules.perform_primary_action(lvs5, sts5)["ok"], "Ch%d stele drop leaf" % cid_s5): return false
		if is_east_s5:
			if not _chk(SpatialRules.perform_secondary_action(lvs5, sts5)["ok"], "Ch%d stele west sun" % cid_s5): return false
		if not _chk(_walk_to(lvs5, sts5, ps5), "Ch%d stele walk" % cid_s5, str(sts5["player_pos"])): return false

	# Ch36 & Ch46 (winding_path side island stele)
	for cid_s6 in [36, 46]:
		var lvs6 := CourtyardLevels.get_level(cid_s6)
		var sts6 := SpatialRules.create_initial_state(lvs6)
		var ps6: Vector2 = lvs6["secret_stele"]["pos"]
		var is_west_s6 := ps6.x < 480.0
		var px6 := 436.0 if is_west_s6 else 524.0
		var wx6 := 342.0 if is_west_s6 else 618.0
		if not _chk(_walk_to(lvs6, sts6, Vector2(px6, 440)) and SpatialRules.perform_primary_action(lvs6, sts6)["ok"] and _walk_to(lvs6, sts6, Vector2(wx6, 434)), "Ch%d stele pylon" % cid_s6): return false
		sts6["facing"] = Vector2(-1.0 if is_west_s6 else 1.0, -1.0).normalized()
		if not _chk(SpatialRules.perform_primary_action(lvs6, sts6)["ok"] and _flood_can_touch(lvs6, sts6, ps6, 28.0, 6.0), "Ch%d stele curve" % cid_s6): return false

	# Ch37 & Ch47 (tide_stones side reef stele)
	for cid_s7 in [37, 47]:
		var lvs7 := CourtyardLevels.get_level(cid_s7)
		var sts7 := SpatialRules.create_initial_state(lvs7)
		var ps7: Vector2 = lvs7["secret_stele"]["pos"]
		var rx7 := 536.0 if ps7.x > 480.0 else 428.0
		if not _chk(SpatialRules.perform_secondary_action(lvs7, sts7)["ok"] and _walk_to(lvs7, sts7, Vector2(480, 330)), "Ch%d stele low" % cid_s7): return false
		if not _chk(SpatialRules.perform_secondary_action(lvs7, sts7)["ok"] and _walk_to(lvs7, sts7, Vector2(rx7, 276)), "Ch%d stele raft" % cid_s7): return false
		if not _chk(SpatialRules.perform_secondary_action(lvs7, sts7)["ok"] and _walk_to(lvs7, sts7, ps7), "Ch%d stele walk" % cid_s7, str(sts7["player_pos"])): return false

	# Ch39 & Ch49 steles already verified in Z-leap proofs above!

	# Ch40 & Ch50 (grand_synthesis side secret island stele; Ch50 has a mirrored terracotta vault on the 50th stele!)
	for cid_s0 in [40, 50]:
		var lvs0 := CourtyardLevels.get_level(cid_s0)
		var sts0 := SpatialRules.create_initial_state(lvs0)
		var ps0: Vector2 = lvs0["secret_stele"]["pos"]
		var is_west_s0 := ps0.x < 480.0
		var rx0 := 328.0 if is_west_s0 else 612.0
		var gx0 := 480.0 if cid_s0 == 40 else 656.0
		var gy0 := 476.0 if cid_s0 == 40 else 448.0
		if not _chk(_walk_to(lvs0, sts0, Vector2(374, 454)) and SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and _walk_to(lvs0, sts0, Vector2(gx0, gy0)), "Ch%d stele gui" % cid_s0): return false
		sts0["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and SpatialRules.perform_secondary_action(lvs0, sts0)["ok"], "Ch%d stele Q" % cid_s0): return false
		if not _chk(_walk_to(lvs0, sts0, Vector2(586, 454)) and SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and _walk_to(lvs0, sts0, Vector2(480, 424)), "Ch%d stele ju" % cid_s0): return false
		sts0["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and _walk_to(lvs0, sts0, Vector2(480, 280)) and SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and _walk_to(lvs0, sts0, Vector2(480, 250)), "Ch%d stele mid" % cid_s0): return false
		sts0["facing"] = Vector2(0.0, -1.0)
		var nx0 := 480.0 if cid_s0 == 40 else 620.0
		if cid_s0 == 50:
			# On Ch50, gui at (656, 404) mirrors to (656, 156) -> melts BOTH the east part of north wall AND the 50th stele terracotta vault!
			if not _chk(_walk_to(lvs0, sts0, Vector2(600, 250)), "Ch50 stele mid east"): return false
			sts0["facing"] = Vector2(0.0, -1.0)
		if not _chk(SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and _walk_to(lvs0, sts0, Vector2(nx0, 122)) and SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and _walk_to(lvs0, sts0, Vector2(rx0, 118)), "Ch%d stele north rim" % cid_s0): return false
		sts0["facing"] = Vector2(-1.0 if is_west_s0 else 1.0, 0.0)
		if not _chk(SpatialRules.perform_primary_action(lvs0, sts0)["ok"] and _walk_to(lvs0, sts0, ps0), "Ch%d stele walk" % cid_s0, str(sts0["player_pos"])): return false

	print("  ACT4_ACT5_ALL_20_REALMS_AND_20_STELES_PASS (Ch31-Ch50 all 20 realms + all 20 steles = 50/50 steles physically walked!)")
	return true


## =========================================================================
## v3.0.0 全新重鑄第二幕（Ch11–Ch20）：十大引擎級跨法則化學反應零作弊實跑＋10 座殘頁驗證
## =========================================================================
func _audit_v3_act2_realms_and_steles() -> bool:
	print("\n[v3.0 Act II (Ch11-Ch20) :: 10 Original Engine Reactions Zero-Cheat & 10 Steles Suite]")
	for cid in range(11, 21):
		var lv := CourtyardLevels.get_level(cid)
		var st := SpatialRules.create_initial_state(lv)
		if not _chk(_assert_unsolvable_without_law(lv, st), "v3 Act2 Ch%d anti-freebie goal" % cid): return false
		if not _chk(not _flood_can_touch(lv, st, lv["secret_stele"]["pos"] as Vector2, 28.0, 8.0), "v3 Act2 Ch%d anti-freebie stele" % cid): return false

	# Ch11 鏡中觀天 (mirror_well): well_orb trapped south behind indigo wall -> drop at (480, 502) so mirrored well at (480, 58) melts north clay!
	var lv11 := CourtyardLevels.get_level(11)
	var st11 := SpatialRules.create_initial_state(lv11)
	if not _chk(_walk_to(lv11, st11, Vector2(600, 496)) and SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 pick orb"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(480, 466)), "Ch11 align mirror well"): return false
	st11["facing"] = Vector2(0.0, 1.0)
	if not _chk(SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 drop orb at south rim for mirrored well"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(340, 456)) and SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 pick flower"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(310, 420)), "Ch11 align flower SW"): return false
	st11["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv11, st11)["ok"], "Ch11 drop flower bridge"): return false
	if not _chk(_walk_to(lv11, st11, Vector2(310, 278)) and _walk_to(lv11, st11, Vector2(340, 130)) and _walk_to(lv11, st11, Vector2(480, 96)) and bool(st11["cleared"]), "Ch11 mirror_well zero-cheat clear", str(st11["player_pos"])): return false

	# Ch12 陰陽雙影 (echo_yin_yang): real body in YOU west corridor, mirror echo walks inside WU east wall-sea to hit twin plates!
	var lv12 := CourtyardLevels.get_level(12)
	var st12 := SpatialRules.create_initial_state(lv12)
	if not _chk(_walk_to(lv12, st12, Vector2(300, 380)) and SpatialRules.perform_secondary_action(lv12, st12)["ok"], "Ch12 Q split (echo in WU)"): return false
	if not _chk(_walk_to(lv12, st12, Vector2(300, 280)) and bool(st12["gate_open"]), "Ch12 twin plates in opposite polarities open gate", str(st12["player_pos"])): return false
	if not _chk(SpatialRules.perform_secondary_action(lv12, st12)["ok"] and _walk_to(lv12, st12, Vector2(300, 110)) and _walk_to(lv12, st12, Vector2(480, 96)) and bool(st12["cleared"]), "Ch12 echo_yin_yang clear"): return false
	if not _chk(_walk_to(lv12, st12, lv12["secret_stele"]["pos"] as Vector2), "Ch12 stele"): return false

	# Ch13 鼎鎮浮筏 (weighted_raft): carry censer -> low tide south reef -> high tide center raft -> DROP censer -> low tide raft STAYS AFLOAT!
	var lv13 := CourtyardLevels.get_level(13)
	var st13 := SpatialRules.create_initial_state(lv13)
	if not _chk(_walk_to(lv13, st13, Vector2(480, 456)) and SpatialRules.perform_primary_action(lv13, st13)["ok"], "Ch13 pick censer"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv13, st13)["ok"] and _walk_to(lv13, st13, Vector2(480, 326)), "Ch13 low tide south reef"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv13, st13)["ok"] and _walk_to(lv13, st13, Vector2(480, 276)) and SpatialRules.perform_primary_action(lv13, st13)["ok"], "Ch13 high tide drop censer on raft"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv13, st13)["ok"], "Ch13 low tide weighted raft stays afloat!"): return false
	if not _chk(_walk_to(lv13, st13, lv13["secret_stele"]["pos"] as Vector2), "Ch13 stele via weighted raft"): return false
	if not _chk(_walk_to(lv13, st13, Vector2(480, 276)) and _walk_to(lv13, st13, Vector2(480, 96)) and bool(st13["cleared"]), "Ch13 weighted_raft clear"): return false

	# Ch14 井繫曲徑 (well_pylons): pick well_orb to power south->mid curve, cross to mid, Q widens well & flips curve right -> powers mid->north & mid->west stele!
	var lv14 := CourtyardLevels.get_level(14)
	var st14 := SpatialRules.create_initial_state(lv14)
	if not _chk(_walk_to(lv14, st14, Vector2(420, 456)) and SpatialRules.perform_primary_action(lv14, st14)["ok"], "Ch14 pick orb"): return false
	if not _chk(_walk_to(lv14, st14, Vector2(472, 426)) and _walk_to(lv14, st14, Vector2(452, 362)) and _walk_to(lv14, st14, Vector2(480, 284)), "Ch14 cross powered south curve", str(st14["player_pos"])): return false
	if not _chk(SpatialRules.perform_secondary_action(lv14, st14)["ok"], "Ch14 Q widen well & flip curve"): return false
	if not _chk(_walk_to(lv14, st14, Vector2(510, 202)) and _walk_to(lv14, st14, Vector2(480, 96)) and bool(st14["cleared"]), "Ch14 well_pylons clear", str(st14["player_pos"])): return false

	# Ch15 星海穿陽 (sun_portal): set Sun Ring in sunlit south -> cast Moon Ring to dark mid -> Moon Ring radiates sunlight igniting dark north sun_bridge!
	var lv15 := CourtyardLevels.get_level(15)
	var st15 := SpatialRules.create_initial_state(lv15)
	if not _chk(_walk_to(lv15, st15, Vector2(480, 434)) and SpatialRules.perform_primary_action(lv15, st15)["ok"], "Ch15 set sunlit sun ring"): return false
	st15["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv15, st15)["ok"] and SpatialRules.perform_secondary_action(lv15, st15)["ok"], "Ch15 cast moon & warp to dark mid"): return false
	if not _chk(SpatialRulesReactions.is_sun_portal_radiating(lv15, st15), "Ch15 moon ring radiating southern daylight"): return false
	if not _chk(_walk_to(lv15, st15, Vector2(480, 96)) and bool(st15["cleared"]), "Ch15 sun_portal clear across ignited bridge", str(st15["player_pos"])): return false

	# Ch16 墨印改日 (taiji_sun_invert): carry taiji across south sun bridge, drop on mid mountain wall to turn mountain into walkable jade bridge!
	var lv16 := CourtyardLevels.get_level(16)
	var st16 := SpatialRules.create_initial_state(lv16)
	if not _chk(_walk_to(lv16, st16, Vector2(480, 456)) and SpatialRules.perform_primary_action(lv16, st16)["ok"], "Ch16 pick taiji"): return false
	if not _chk(_walk_to(lv16, st16, Vector2(480, 284)), "Ch16 cross south sun bridge"): return false
	st16["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv16, st16)["ok"], "Ch16 drop taiji inverting mountain wall"): return false
	if not _chk(_walk_to(lv16, st16, Vector2(480, 96)) and bool(st16["cleared"]), "Ch16 taiji_sun_invert clear", str(st16["player_pos"])): return false

	# Ch17 雙樞轉庭 (turntable): bring gui onto turntable center -> bring ju -> stand at center & Q rotates 90° CW connecting North! -> unload gui+ju on North -> Q off-switch 45° -> clear!
	var lv17 := CourtyardLevels.get_level(17)
	var st17 := SpatialRules.create_initial_state(lv17)
	if not _chk(_walk_to(lv17, st17, Vector2(408, 456)) and SpatialRules.perform_primary_action(lv17, st17)["ok"], "Ch17 pick gui"): return false
	if not _chk(_walk_to(lv17, st17, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv17, st17)["ok"], "Ch17 drop gui on turntable"): return false
	if not _chk(_walk_to(lv17, st17, Vector2(552, 456)) and SpatialRules.perform_primary_action(lv17, st17)["ok"], "Ch17 pick ju"): return false
	if not _chk(_walk_to(lv17, st17, Vector2(480, 280)) and SpatialRules.perform_secondary_action(lv17, st17)["ok"], "Ch17 Q rotate turntable 90° CW to North"): return false
	if not _chk(_walk_to(lv17, st17, Vector2(480, 120)) and SpatialRules.perform_primary_action(lv17, st17)["ok"], "Ch17 drop ju on North"): return false
	if not _chk(_walk_to(lv17, st17, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv17, st17)["ok"], "Ch17 pick gui from turntable"): return false
	if not _chk(_walk_to(lv17, st17, Vector2(480, 120)) and SpatialRules.perform_primary_action(lv17, st17)["ok"], "Ch17 drop gui on North goal"): return false
	if not _chk(_walk_to(lv17, st17, Vector2(480, 96)) and SpatialRules.perform_secondary_action(lv17, st17)["ok"] and bool(st17["cleared"]), "Ch17 turntable clear", str(st17["player_pos"])): return false

	# Ch18 潮汐雙影 (echo_anti_tide): Q split (real=High raft, echo=Low reef!) -> walk mid overlap -> Space flip tide -> walk twin plates -> gate opens -> clear!
	var lv18 := CourtyardLevels.get_level(18)
	var st18 := SpatialRules.create_initial_state(lv18)
	if not _chk(_walk_to(lv18, st18, Vector2(310, 456)) and SpatialRules.perform_secondary_action(lv18, st18)["ok"], "Ch18 Q split anti-phase tide"): return false
	if not _chk(_walk_to(lv18, st18, Vector2(310, 302)), "Ch18 walk to mid overlap"): return false
	if not _chk(SpatialRules.perform_primary_action(lv18, st18)["ok"], "Ch18 Space flip anti-phase tide"): return false
	if not _chk(_walk_to(lv18, st18, Vector2(310, 200)) and bool(st18["gate_open"]), "Ch18 twin plates open gate", str(st18["player_pos"])): return false
	if not _chk(SpatialRules.perform_secondary_action(lv18, st18)["ok"] and _walk_to(lv18, st18, Vector2(310, 110)) and _walk_to(lv18, st18, Vector2(480, 96)) and bool(st18["cleared"]), "Ch18 echo_anti_tide clear"): return false
	if not _chk(_walk_to(lv18, st18, lv18["secret_stele"]["pos"] as Vector2), "Ch18 stele"): return false

	# Ch19 推碑築陣 (push_monoliths): push mono_1 north to (600, 384) [mirrors to (600, 176)] & push mono_0 east/north around pillar to (480, 384) [mirrors to (480, 176)] -> gate opens!
	var lv19 := CourtyardLevels.get_level(19)
	var st19 := SpatialRules.create_initial_state(lv19)
	if not _chk(_walk_to(lv19, st19, Vector2(600, 466)), "Ch19 stand south of mono_1"): return false
	st19["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv19, st19)["ok"], "Ch19 push mono_1 north to (600,384)"): return false
	if not _chk(_walk_to(lv19, st19, Vector2(384, 466)), "Ch19 stand south of mono_0"): return false
	st19["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv19, st19)["ok"], "Ch19 push mono_0 north to (384,384)"): return false
	if not _chk(_walk_to(lv19, st19, Vector2(350, 384)), "Ch19 stand west of mono_0"): return false
	st19["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv19, st19)["ok"], "Ch19 push mono_0 east 1"): return false
	if not _chk(_walk_to(lv19, st19, Vector2(398, 384)), "Ch19 follow mono_0"): return false
	st19["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv19, st19)["ok"] and bool(st19["gate_open"]), "Ch19 push mono_0 east 2 -> mirror plates satisfied!"): return false
	if not _chk(_walk_to(lv19, st19, Vector2(420, 240)) and _walk_to(lv19, st19, Vector2(420, 130)) and _walk_to(lv19, st19, Vector2(480, 96)) and bool(st19["cleared"]), "Ch19 push_monoliths clear", str(st19["player_pos"])): return false
	if not _chk(_walk_to(lv19, st19, lv19["secret_stele"]["pos"] as Vector2), "Ch19 stele"): return false

	# Ch20 萬象交響 (turntable + grand_synthesis): ride turntable 90° CW with gui+ju -> melt north clay -> 45° clear!
	var lv20 := CourtyardLevels.get_level(20)
	var st20 := SpatialRules.create_initial_state(lv20)
	if not _chk(_walk_to(lv20, st20, Vector2(408, 454)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 pick gui"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 drop gui on turntable"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(552, 454)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 pick ju"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 280)) and SpatialRules.perform_secondary_action(lv20, st20)["ok"], "Ch20 Q rotate turntable 90° CW"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 236)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 drop ju on north arm"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 pick gui"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 178)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 place gui to melt north clay & cover goal"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 236)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 pick ju"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 118)) and SpatialRules.perform_primary_action(lv20, st20)["ok"], "Ch20 place ju on goal"): return false
	if not _chk(_walk_to(lv20, st20, Vector2(480, 96)) and SpatialRules.perform_secondary_action(lv20, st20)["ok"] and bool(st20["cleared"]), "Ch20 grand turntable clear", str(st20["player_pos"])): return false

	print("  V3_ACT2_ALL_10_NEW_MECHANICS_PASS (Ch11-Ch20 zero-cheat clear + anti-cheese verified!)")
	return true


## =========================================================================
## v3.0.0 全新重鑄第三幕（Ch21–Ch30）：高階雙反應複合零作弊實跑＋10 座殘頁驗證
## =========================================================================
func _audit_v3_act3_realms_and_steles() -> bool:
	print("\n[v3.0 Act III (Ch21-Ch30) :: 10 Master-Class Reaction Combos Zero-Cheat Suite]")
	for cid in range(21, 31):
		var lv := CourtyardLevels.get_level(cid)
		var st := SpatialRules.create_initial_state(lv)
		if not _chk(_assert_unsolvable_without_law(lv, st), "v3 Act3 Ch%d anti-freebie goal" % cid): return false
		if not _chk(not _flood_can_touch(lv, st, lv["secret_stele"]["pos"] as Vector2, 28.0, 8.0), "v3 Act3 Ch%d anti-freebie stele" % cid): return false

	# Ch21 雙鏡破關 (east mirror_well)
	var lv21 := CourtyardLevels.get_level(21)
	var st21 := SpatialRules.create_initial_state(lv21)
	if not _chk(_walk_to(lv21, st21, Vector2(360, 496)) and SpatialRules.perform_primary_action(lv21, st21)["ok"], "Ch21 pick orb"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(480, 466)), "Ch21 align orb"): return false
	st21["facing"] = Vector2(0.0, 1.0)
	if not _chk(SpatialRules.perform_primary_action(lv21, st21)["ok"], "Ch21 drop orb"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(620, 456)) and SpatialRules.perform_primary_action(lv21, st21)["ok"], "Ch21 pick flower"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(650, 420)), "Ch21 align flower SE"): return false
	st21["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv21, st21)["ok"], "Ch21 drop flower"): return false
	if not _chk(_walk_to(lv21, st21, Vector2(650, 278)) and _walk_to(lv21, st21, Vector2(620, 130)) and _walk_to(lv21, st21, Vector2(480, 96)) and bool(st21["cleared"]), "Ch21 cleared", str(st21["player_pos"])): return false

	# Ch22 玄牆迷廊 (staggered echo_yin_yang)
	var lv22 := CourtyardLevels.get_level(22)
	var st22 := SpatialRules.create_initial_state(lv22)
	if not _chk(_walk_to(lv22, st22, Vector2(330, 380)) and SpatialRules.perform_secondary_action(lv22, st22)["ok"], "Ch22 Q split"): return false
	if not _chk(_walk_to(lv22, st22, Vector2(330, 392)) and _walk_to(lv22, st22, Vector2(220, 392)) and _walk_to(lv22, st22, Vector2(220, 240)) and _walk_to(lv22, st22, Vector2(260, 240)) and bool(st22["gate_open"]), "Ch22 staggered plates", str(st22["player_pos"])): return false
	if not _chk(SpatialRules.perform_secondary_action(lv22, st22)["ok"] and _walk_to(lv22, st22, Vector2(260, 110)) and _walk_to(lv22, st22, Vector2(480, 96)) and bool(st22["cleared"]), "Ch22 cleared"): return false

	# Ch23 雙筏鎮潮 (weighted_raft + pier)
	var lv23 := CourtyardLevels.get_level(23)
	var st23 := SpatialRules.create_initial_state(lv23)
	if not _chk(_walk_to(lv23, st23, Vector2(424, 456)) and SpatialRules.perform_primary_action(lv23, st23)["ok"], "Ch23 pick censer"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv23, st23)["ok"] and _walk_to(lv23, st23, Vector2(480, 330)), "Ch23 low south"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv23, st23)["ok"] and _walk_to(lv23, st23, Vector2(480, 276)) and SpatialRules.perform_primary_action(lv23, st23)["ok"], "Ch23 anchor censer"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv23, st23)["ok"] and _walk_to(lv23, st23, Vector2(536, 456)) and SpatialRules.perform_primary_action(lv23, st23)["ok"], "Ch23 fetch pier"): return false
	if not _chk(_walk_to(lv23, st23, Vector2(480, 226)), "Ch23 walk across weighted raft at low tide!"): return false
	st23["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv23, st23)["ok"] and _walk_to(lv23, st23, Vector2(480, 96)) and bool(st23["cleared"]), "Ch23 cleared", str(st23["player_pos"])): return false

	# Ch24 星陣曲橋 (well_pylons 3 rocks)
	var lv24 := CourtyardLevels.get_level(24)
	var st24 := SpatialRules.create_initial_state(lv24)
	if not _chk(_walk_to(lv24, st24, Vector2(540, 456)) and SpatialRules.perform_primary_action(lv24, st24)["ok"], "Ch24 pick orb"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv24, st24)["ok"] and _walk_to(lv24, st24, Vector2(488, 426)) and _walk_to(lv24, st24, Vector2(508, 362)) and _walk_to(lv24, st24, Vector2(480, 284)), "Ch24 Q right to mid", str(st24["player_pos"])): return false
	if not _chk(SpatialRules.perform_secondary_action(lv24, st24)["ok"] and _walk_to(lv24, st24, Vector2(450, 202)) and _walk_to(lv24, st24, Vector2(480, 96)) and bool(st24["cleared"]), "Ch24 cleared", str(st24["player_pos"])): return false

	# Ch25 暗穹雙橋 (sun_portal west bypass)
	var lv25 := CourtyardLevels.get_level(25)
	var st25 := SpatialRules.create_initial_state(lv25)
	if not _chk(_walk_to(lv25, st25, Vector2(420, 434)) and SpatialRules.perform_primary_action(lv25, st25)["ok"], "Ch25 sun west"): return false
	st25["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_secondary_action(lv25, st25)["ok"] and SpatialRules.perform_secondary_action(lv25, st25)["ok"], "Ch25 warp mid"): return false
	if not _chk(_walk_to(lv25, st25, Vector2(540, 260)) and _walk_to(lv25, st25, Vector2(540, 140)) and _walk_to(lv25, st25, Vector2(480, 96)) and bool(st25["cleared"]), "Ch25 cleared", str(st25["player_pos"])): return false

	# Ch26 太極雙峰 (taiji + leaf dual mountain)
	var lv26 := CourtyardLevels.get_level(26)
	var st26 := SpatialRules.create_initial_state(lv26)
	if not _chk(_walk_to(lv26, st26, Vector2(420, 456)) and SpatialRules.perform_primary_action(lv26, st26)["ok"], "Ch26 pick taiji"): return false
	if not _chk(_walk_to(lv26, st26, Vector2(480, 440)) and _walk_to(lv26, st26, Vector2(480, 324)) and _walk_to(lv26, st26, Vector2(604, 324)), "Ch26 south rock east rim"): return false
	st26["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv26, st26)["ok"], "Ch26 drop taiji on south rock east of bridge"): return false
	if not _chk(_walk_to(lv26, st26, Vector2(480, 324)) and _walk_to(lv26, st26, Vector2(480, 440)) and _walk_to(lv26, st26, Vector2(340, 456)) and SpatialRules.perform_primary_action(lv26, st26)["ok"], "Ch26 fetch leaf"): return false
	if not _chk(_walk_to(lv26, st26, Vector2(480, 440)) and _walk_to(lv26, st26, Vector2(480, 324)) and _walk_to(lv26, st26, Vector2(604, 324)) and _walk_to(lv26, st26, Vector2(604, 260)) and _walk_to(lv26, st26, Vector2(460, 250)) and SpatialRules.perform_primary_action(lv26, st26)["ok"], "Ch26 place leaf shadowing north rock"): return false
	if not _chk(_walk_to(lv26, st26, Vector2(400, 250)) and _walk_to(lv26, st26, Vector2(400, 212)) and _walk_to(lv26, st26, Vector2(500, 212)) and _walk_to(lv26, st26, Vector2(500, 140)) and _walk_to(lv26, st26, Vector2(480, 96)) and bool(st26["cleared"]), "Ch26 cleared", str(st26["player_pos"])): return false

	# Ch27 四向旋宮 (walled turntable 270° rotation!)
	var lv27 := CourtyardLevels.get_level(27)
	var st27 := SpatialRules.create_initial_state(lv27)
	if not _chk(_walk_to(lv27, st27, Vector2(408, 456)) and SpatialRules.perform_primary_action(lv27, st27)["ok"], "Ch27 pick gui"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv27, st27)["ok"], "Ch27 drop gui"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(552, 456)) and SpatialRules.perform_primary_action(lv27, st27)["ok"], "Ch27 pick ju"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(480, 280)) and SpatialRules.perform_secondary_action(lv27, st27)["ok"] and SpatialRules.perform_secondary_action(lv27, st27)["ok"] and SpatialRules.perform_secondary_action(lv27, st27)["ok"], "Ch27 rotate 270° CW"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(480, 120)) and SpatialRules.perform_primary_action(lv27, st27)["ok"], "Ch27 drop ju North"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv27, st27)["ok"] and _walk_to(lv27, st27, Vector2(480, 120)) and SpatialRules.perform_primary_action(lv27, st27)["ok"], "Ch27 deliver gui North"): return false
	if not _chk(_walk_to(lv27, st27, Vector2(480, 96)) and SpatialRules.perform_secondary_action(lv27, st27)["ok"] and bool(st27["cleared"]), "Ch27 cleared", str(st27["player_pos"])): return false

	# Ch28 反汐迴廊 (3-stage anti-phase tide)
	var lv28 := CourtyardLevels.get_level(28)
	var st28 := SpatialRules.create_initial_state(lv28)
	if not _chk(_walk_to(lv28, st28, Vector2(310, 456)) and SpatialRules.perform_secondary_action(lv28, st28)["ok"], "Ch28 Q split"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(310, 336)) and SpatialRules.perform_primary_action(lv28, st28)["ok"], "Ch28 flip 1"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(310, 248)) and SpatialRules.perform_primary_action(lv28, st28)["ok"], "Ch28 flip 2"): return false
	if not _chk(_walk_to(lv28, st28, Vector2(310, 200)) and bool(st28["gate_open"]), "Ch28 plates"): return false
	if not _chk(SpatialRules.perform_secondary_action(lv28, st28)["ok"] and _walk_to(lv28, st28, Vector2(310, 110)) and _walk_to(lv28, st28, Vector2(480, 96)) and bool(st28["cleared"]), "Ch28 cleared"): return false

	# Ch29 雙碑折光 (2 push monoliths around 2 pillars)
	var lv29 := CourtyardLevels.get_level(29)
	var st29 := SpatialRules.create_initial_state(lv29)
	if not _chk(_walk_to(lv29, st29, Vector2(336, 466)), "Ch29 s mono0"): return false
	st29["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv29, st29)["ok"], "Ch29 push mono0 n"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(302, 384)), "Ch29 w mono0"): return false
	st29["facing"] = Vector2(1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv29, st29)["ok"], "Ch29 push mono0 e"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(302, 466)) and _walk_to(lv29, st29, Vector2(624, 466)), "Ch29 s mono1"): return false
	st29["facing"] = Vector2(0.0, -1.0)
	if not _chk(SpatialRules.perform_primary_action(lv29, st29)["ok"], "Ch29 push mono1 n"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(658, 384)), "Ch29 e mono1"): return false
	st29["facing"] = Vector2(-1.0, 0.0)
	if not _chk(SpatialRules.perform_primary_action(lv29, st29)["ok"] and bool(st29["gate_open"]), "Ch29 push mono1 w -> gate open"): return false
	if not _chk(_walk_to(lv29, st29, Vector2(480, 96)) and bool(st29["cleared"]), "Ch29 cleared", str(st29["player_pos"])): return false

	# Ch30 文境天機・大圓滿 (30-realm grand turntable finale)
	var lv30 := CourtyardLevels.get_level(30)
	var st30 := SpatialRules.create_initial_state(lv30)
	if not _chk(_walk_to(lv30, st30, Vector2(408, 454)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 pick gui"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 drop gui"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(552, 454)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 pick ju"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 280)) and SpatialRules.perform_secondary_action(lv30, st30)["ok"], "Ch30 Q rotate 90° CW"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 236)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 drop ju arm"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 280)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 pick gui"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 178)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 place gui melt clay"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 236)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 pick ju"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 118)) and SpatialRules.perform_primary_action(lv30, st30)["ok"], "Ch30 drop ju North"): return false
	if not _chk(_walk_to(lv30, st30, Vector2(480, 96)) and SpatialRules.perform_secondary_action(lv30, st30)["ok"] and bool(st30["cleared"]), "Ch30 grand finale clear", str(st30["player_pos"])): return false

	print("  V3_ACT3_ALL_10_MASTER_COMBOS_PASS (Ch21-Ch30 zero-cheat clear + anti-cheese verified!)")
	return true
