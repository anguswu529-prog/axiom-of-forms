extends Node
## 離線盲測遙測紀錄器（100% 本機、零聯網，供 itch.io／Steam 新品節陌生人試玩回報中離點、思考耗時與提示使用量）

const REPORT_PATH := "user://playtest_report.txt"

var _records: Dictionary = {} # cid (int) -> Dictionary
var _active_cid: int = 0
var _active_since_ms: int = 0


func enter_chapter(cid: int) -> void:
	_flush_active_time()
	_active_cid = cid
	_active_since_ms = Time.get_ticks_msec()
	if not _records.has(cid):
		_records[cid] = {
			"time_ms": 0,
			"actions": 0,
			"undos": 0,
			"resets": 0,
			"max_hint_stage": 0,
			"cleared": false,
		}


func record_action(cid: int) -> void:
	if not _records.has(cid):
		enter_chapter(cid)
	_records[cid]["actions"] = int(_records[cid]["actions"]) + 1


func record_undo(cid: int) -> void:
	if not _records.has(cid):
		enter_chapter(cid)
	_records[cid]["undos"] = int(_records[cid]["undos"]) + 1


func record_reset(cid: int) -> void:
	if not _records.has(cid):
		enter_chapter(cid)
	_records[cid]["resets"] = int(_records[cid]["resets"]) + 1


func record_hint(cid: int, stage: int) -> void:
	if not _records.has(cid):
		enter_chapter(cid)
	_records[cid]["max_hint_stage"] = maxi(int(_records[cid]["max_hint_stage"]), stage)


func record_clear(cid: int, actions: int) -> void:
	_flush_active_time()
	if not _records.has(cid):
		enter_chapter(cid)
	_records[cid]["cleared"] = true
	_records[cid]["actions"] = maxi(int(_records[cid]["actions"]), actions)
	_active_since_ms = Time.get_ticks_msec()


func _flush_active_time() -> void:
	if _active_cid > 0 and _records.has(_active_cid) and _active_since_ms > 0:
		var dt := maxi(0, Time.get_ticks_msec() - _active_since_ms)
		_records[_active_cid]["time_ms"] = int(_records[_active_cid]["time_ms"]) + dt
	_active_since_ms = Time.get_ticks_msec()


func build_report_text() -> String:
	_flush_active_time()
	var lines: Array[String] = [
		"=== AXIOM OF FORMS :: OFFLINE PLAYTEST REPORT ===",
		"Locale: %s | Demo: %s" % [GameState.locale if GameState != null else "zh_TW", str(GameState.is_demo_build()) if GameState != null else "false"],
		"Ch | Cleared | Time(s) | Actions | Undos | Resets | HintStage",
	]
	var cids: Array = _records.keys()
	cids.sort()
	for cid in cids:
		var r: Dictionary = _records[cid]
		lines.append("Ch%02d | %s | %.1f | %d | %d | %d | %d" % [
			int(cid),
			"YES" if bool(r["cleared"]) else "NO",
			float(r["time_ms"]) / 1000.0,
			int(r["actions"]),
			int(r["undos"]),
			int(r["resets"]),
			int(r["max_hint_stage"]),
		])
	return "\n".join(lines)


func save_report() -> bool:
	var f := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(build_report_text())
	f.close()
	return true
