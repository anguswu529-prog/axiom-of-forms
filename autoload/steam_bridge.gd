extends Node
## Steamworks 商業抽象層（透過 GodotSteam GDExtension 動態對接成就、雲端存檔、Steam 工作坊與 Steam Deck）
## 未安裝 GodotSteam 或離線遊玩時自動靜默降級、零報錯；正式取得 App ID 並放入 GDExtension 後即插即用。

const STEAM_APP_ID: int = 480 # 開發測試用 Spacewar ID；取得 Steamworks App ID 後替換此常數
const STORE_URL_FALLBACK: String = "https://store.steampowered.com/"
const CLOUD_SAVE_FILE: String = "axiom_save_v2.json"

signal steam_initialized(ok: bool)
signal workshop_publish_finished(ok: bool, msg: String, published_file_id: int)

var is_active: bool = false
var is_deck: bool = false
var steam_user_id: int = 0
var steam_user_name: String = ""

var _steam: Object = null
var _pending_ugc_bp: Dictionary = {}
var _pending_ugc_preview: String = ""


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_try_init_steam()
	if GameState != null:
		GameState.achievement_unlocked.connect(_on_game_achievement_unlocked)


func _process(_delta: float) -> void:
	if is_active and _steam != null:
		_steam.call("run_callbacks")


func _try_init_steam() -> void:
	if not Engine.has_singleton("Steam"):
		is_active = false
		steam_initialized.emit(false)
		return
	_steam = Engine.get_singleton("Steam")
	if _steam == null or not _steam.has_method("steamInitEx"):
		is_active = false
		steam_initialized.emit(false)
		return
	var resp: Variant = _steam.call("steamInitEx", false)
	if typeof(resp) == TYPE_DICTIONARY and int((resp as Dictionary).get("status", -1)) == 0:
		is_active = true
		steam_user_id = int(_steam.call("getSteamID")) if _steam.has_method("getSteamID") else 0
		steam_user_name = str(_steam.call("getPersonaName")) if _steam.has_method("getPersonaName") else ""
		is_deck = bool(_steam.call("isSteamRunningOnSteamDeck")) if _steam.has_method("isSteamRunningOnSteamDeck") else false
		if _steam.has_signal("item_created"):
			_steam.connect("item_created", Callable(self, "_on_ugc_item_created"))
		if _steam.has_signal("item_updated"):
			_steam.connect("item_updated", Callable(self, "_on_ugc_item_updated"))
		if is_deck and GameState != null:
			GameState.set_input_device_gamepad(true)
			if GameState.font_scale < 1.05:
				GameState.set_font_scale(1.12)
		sync_all_unlocked_achievements()
	else:
		is_active = false
	steam_initialized.emit(is_active)


func _on_game_achievement_unlocked(ach: Dictionary) -> void:
	var aid := str(ach.get("id", ""))
	if aid != "":
		unlock_achievement(aid)


func unlock_achievement(api_name: String) -> bool:
	if not is_active or _steam == null or api_name == "":
		return false
	if _steam.has_method("getAchievement"):
		var st_v: Variant = _steam.call("getAchievement", api_name)
		if typeof(st_v) == TYPE_DICTIONARY and bool((st_v as Dictionary).get("achieved", false)):
			return true
	if _steam.has_method("setAchievement") and _steam.has_method("storeStats"):
		_steam.call("setAchievement", api_name)
		_steam.call("storeStats")
		return true
	return false


func sync_all_unlocked_achievements() -> void:
	if not is_active or GameState == null:
		return
	for aid in GameState.achievements.keys():
		if bool(GameState.achievements.get(aid, false)):
			unlock_achievement(str(aid))


## Steam 雲端存檔寫入（Steam Remote Storage）
func sync_save_to_cloud(file_name: String, utf8_json: String) -> bool:
	if not is_active or _steam == null or not _steam.has_method("fileWrite"):
		return false
	var bytes := utf8_json.to_utf8_buffer()
	return bool(_steam.call("fileWrite", file_name, bytes, bytes.size()))


## Steam 雲端存檔讀取
func pull_save_from_cloud(file_name: String) -> String:
	if not is_active or _steam == null:
		return ""
	if not _steam.has_method("fileExists") or not bool(_steam.call("fileExists", file_name)):
		return ""
	var sz: int = int(_steam.call("getFileSize", file_name))
	if sz <= 0 or sz > GameState.MAX_SAVE_BYTES:
		return ""
	var res_v: Variant = _steam.call("fileRead", file_name, sz)
	if typeof(res_v) == TYPE_DICTIONARY:
		var res: Dictionary = res_v
		if int(res.get("ret", 0)) > 0 and res.has("buffer"):
			return (res["buffer"] as PackedByteArray).get_string_from_utf8()
	return ""


## Steam 工作坊（UGC）：將自造工坊藍圖封裝為 AXF1 短碼並上架工作坊
func publish_blueprint_to_workshop(bp: Dictionary, preview_png_path: String = "") -> Dictionary:
	if not is_active or _steam == null or not _steam.has_method("createItem"):
		return {"ok": false, "msg": "目前處於離線模式（未連結 Steam 用戶端），請先使用 AXF1 短碼或卷軸名片分享。"}
	var enc := ForgeCodec.encode_blueprint(bp)
	if not bool(enc.get("ok", false)):
		return {"ok": false, "msg": str(enc.get("msg", "藍圖編碼失敗。"))}
	_pending_ugc_bp = bp.duplicate(true)
	_pending_ugc_bp["_encoded_axf1"] = str(enc["code"])
	_pending_ugc_preview = preview_png_path
	_steam.call("createItem", STEAM_APP_ID, 0) # k_EWorkshopFileTypeCommunity = 0
	return {"ok": true, "msg": "已向 Steam 工作坊送出建立請求，請稍候…"}


func _on_ugc_item_created(result: int, file_id: int, _accept_tos: bool) -> void:
	if result != 1 or _steam == null or _pending_ugc_bp.is_empty():
		workshop_publish_finished.emit(false, "Steam 工作坊建立失敗（錯誤碼 %d）。" % result, 0)
		return
	var stage_dir := ProjectSettings.globalize_path("user://steam_ugc_stage_%d" % file_id)
	DirAccess.make_dir_recursive_absolute(stage_dir)
	var f := FileAccess.open(stage_dir.path_join("blueprint.axf1"), FileAccess.WRITE)
	if f != null:
		f.store_string(str(_pending_ugc_bp.get("_encoded_axf1", "")))
		f.close()
	var handle: int = int(_steam.call("startItemUpdate", STEAM_APP_ID, file_id))
	_steam.call("setItemTitle", handle, str(_pending_ugc_bp.get("title", "未命名文境")))
	_steam.call("setItemDescription", handle, str(_pending_ugc_bp.get("quote", "Axiom of Forms Custom Courtyard")))
	_steam.call("setItemVisibility", handle, 0) # Public
	_steam.call("setItemContent", handle, stage_dir)
	if _pending_ugc_preview != "" and FileAccess.file_exists(_pending_ugc_preview):
		_steam.call("setItemPreview", handle, ProjectSettings.globalize_path(_pending_ugc_preview))
	_steam.call("submitItemUpdate", handle, "Published via Axiom Forge")


func _on_ugc_item_updated(result: int, _accept_tos: bool) -> void:
	_pending_ugc_bp.clear()
	_pending_ugc_preview = ""
	if result == 1:
		workshop_publish_finished.emit(true, "已成功發布至 Steam 工作坊！", 0)
	else:
		workshop_publish_finished.emit(false, "Steam 工作坊上傳失敗（錯誤碼 %d）。" % result, 0)


## 讀取已訂閱的 Steam 工作坊藍圖（自動經 ForgeCodec 安全校驗防惡意 payload）
func get_subscribed_workshop_blueprints() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not is_active or _steam == null or not _steam.has_method("getSubscribedItems"):
		return out
	var items_v: Variant = _steam.call("getSubscribedItems")
	if typeof(items_v) != TYPE_ARRAY:
		return out
	for fid in (items_v as Array):
		var info_v: Variant = _steam.call("getItemInstallInfo", int(fid))
		if typeof(info_v) != TYPE_DICTIONARY:
			continue
		var info: Dictionary = info_v
		if not bool(info.get("ret", false)):
			continue
		var axf_path := str(info.get("folder", "")).path_join("blueprint.axf1")
		if not FileAccess.file_exists(axf_path):
			continue
		var f := FileAccess.open(axf_path, FileAccess.READ)
		if f == null:
			continue
		var dec := ForgeCodec.decode_code(f.get_as_text())
		f.close()
		if bool(dec.get("ok", false)):
			var bp: Dictionary = dec["blueprint"]
			bp["_workshop_id"] = int(fid)
			out.append(bp)
	return out


## 開啟 Steam 商店頁（支援 Demo 引導加入願望清單）
func open_store_page(fallback_url: String = STORE_URL_FALLBACK) -> void:
	if is_active and _steam != null and _steam.has_method("activateGameOverlayToStore"):
		_steam.call("activateGameOverlayToStore", STEAM_APP_ID, 0)
	elif fallback_url != "":
		OS.shell_open(fallback_url)


func get_status_summary() -> Dictionary:
	return {
		"active": is_active,
		"app_id": STEAM_APP_ID,
		"steam_deck": is_deck,
		"user_id": steam_user_id,
		"user_name": steam_user_name,
	}
