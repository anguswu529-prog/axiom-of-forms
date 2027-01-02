class_name ForgeCodec
extends RefCounted
## 《文境造景・Axiom Forge》離線分享短碼編解碼器（AXF1:<8碼SHA256校驗>:<URL-Safe Base64 Deflate>）
## 強制執行：自證門禁檢查、解壓上限防壓縮炸彈（32KB）、SHA-256 校驗與基準封印驗真、零崩潰嚴格型別清洗

const PREFIX := "AXF1:"
const MAX_RAW_INPUT_CHARS := 65536
const MAX_CODE_CHARS := 8192
const MAX_UNCOMPRESSED_BYTES := 32768


## 封裝已通過作者自證之藍圖為可分享之 AXF1 離線卷軸短碼
static func encode_blueprint(raw_bp: Dictionary, require_verified: bool = true) -> Dictionary:
	var bp := ForgeSchema.sanitize_blueprint(raw_bp)
	if require_verified and not bool(bp.get("author_verified", false)):
		return {"ok": false, "code": "", "msg": LocForge.tr_f("請先親手實機「自證通關」一次，確認關卡可解後方可匯出分享碼。")}

	var compact := _to_compact_dict(bp)
	var json_bytes := JSON.stringify(compact).to_utf8_buffer()
	var comp_bytes := json_bytes.compress(FileAccess.COMPRESSION_DEFLATE)
	var b64 := _to_url_b64(comp_bytes)
	var chk := ForgeSchema.sha256_prefix(b64.to_utf8_buffer(), 8)
	var full_code := "%s%s:%s" % [PREFIX, chk, b64]
	if full_code.length() > MAX_CODE_CHARS:
		return {"ok": false, "code": "", "msg": LocForge.tr_f("庭院物件過多超出短碼上限，請精簡後再匯出。")}
	return {"ok": true, "code": full_code, "msg": LocForge.fmt("已生成文境分享短碼（%d 字元）。", [full_code.length()])}


## 安全解碼外部貼上之 AXF1 分享短碼（支援整段社群邀請文案、前後留言或單行貼上自動精準擷取，並嚴守壓縮炸彈／篡改／畸形防護）
static func decode_code(raw_input: String) -> Dictionary:
	if raw_input.length() > MAX_RAW_INPUT_CHARS:
		return {"ok": false, "blueprint": {}, "msg": LocForge.fmt("貼上文字超過安全長度上限（%d 字元），已拒絕解析。", [MAX_RAW_INPUT_CHARS])}
	var raw := raw_input.strip_edges()
	if raw == "":
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("請先貼上以 AXF1: 開頭的文境分享短碼。")}
	var candidates: Array[String] = []
	var seen_cands: Dictionary = {}
	var rx_single := RegEx.new()
	if rx_single.compile("AXF1:[0-9a-fA-F]{8}:[A-Za-z0-9_\\-]+") == OK:
		var matches := rx_single.search_all(raw)
		for i in range(matches.size() - 1, -1, -1):
			var s_m := matches[i].get_string()
			if s_m.length() <= MAX_CODE_CHARS and not seen_cands.has(s_m):
				seen_cands[s_m] = true
				candidates.append(s_m)
	var rx_wrap := RegEx.new()
	if rx_wrap.compile("AXF1:[0-9a-fA-F]{8}:[A-Za-z0-9_\\-\\r\\n]+") == OK:
		var wmatches := rx_wrap.search_all(raw)
		for i in range(wmatches.size() - 1, -1, -1):
			var lines := wmatches[i].get_string().replace("\r", "").split("\n", false)
			var prefix_cands: Array[String] = []
			var acc := ""
			var max_l := mini(lines.size(), 96)
			for li in range(max_l):
				acc += lines[li]
				if acc.length() > MAX_CODE_CHARS:
					break
				prefix_cands.append(acc)
			for pi in range(prefix_cands.size() - 1, -1, -1):
				var pc := prefix_cands[pi]
				if not seen_cands.has(pc):
					seen_cands[pc] = true
					candidates.append(pc)
	var trimmed := ""
	for cand in candidates:
		if cand.length() <= MAX_CODE_CHARS and _candidate_checksum_ok(cand):
			trimmed = cand
			break
	if trimmed == "":
		if not candidates.is_empty():
			trimmed = candidates[0]
		else:
			trimmed = raw.replace("\r", "").replace("\n", "").replace(" ", "")
	if trimmed.length() > MAX_CODE_CHARS:
		return {"ok": false, "blueprint": {}, "msg": LocForge.fmt("分享碼長度超過安全上限（%d 字元），已拒絕載入。", [MAX_CODE_CHARS])}
	if not trimmed.begins_with(PREFIX):
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("分享碼格式不符（須以 AXF1: 開頭）。")}

	var body := trimmed.substr(PREFIX.length())
	var colon := body.find(":")
	if colon != 8 or colon >= body.length() - 2:
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("分享碼校驗標頭毀損，請確認是否完整複製。")}
	var claimed_chk := body.substr(0, 8).to_lower()
	var b64 := body.substr(9)
	if ForgeSchema.sha256_prefix(b64.to_utf8_buffer(), 8) != claimed_chk:
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("分享碼校驗和核對失敗，內容可能殘缺或遭竄改。")}

	var comp_bytes := _from_url_b64(b64)
	if comp_bytes.is_empty():
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("分享碼編碼內容無效，無法解析。")}

	var json_bytes := comp_bytes.decompress_dynamic(MAX_UNCOMPRESSED_BYTES, FileAccess.COMPRESSION_DEFLATE)
	if json_bytes.is_empty():
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("分享碼解壓失敗或超過安全容量上限。")}

	var parsed: Variant = JSON.parse_string(json_bytes.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("分享碼內含非預期資料結構，已拒絕載入。")}

	var bp := _from_compact_dict(parsed as Dictionary)
	var clean := ForgeSchema.sanitize_blueprint(bp)
	if not bool(clean.get("author_verified", false)):
		return {"ok": false, "blueprint": {}, "msg": LocForge.tr_f("此分享碼未通過作者自證檢核（或指紋／成績封印不符），已攔截無解與竄改風險。")}
	var play_err := ForgeSchema.validate_playable(clean)
	if play_err != "":
		return {"ok": false, "blueprint": {}, "msg": LocForge.fmt("此分享碼庭院配置無效（%s），已拒絕載入。", [play_err])}
	return {"ok": true, "blueprint": clean, "msg": LocForge.fmt("已成功解讀《%s》（作者 %d 步・%s）。", [str(clean["title"]), int(clean["author_actions"]), ForgeSchema.format_time_ms(int(clean["author_time_ms"]))])}


static func _candidate_checksum_ok(code_str: String) -> bool:
	if not code_str.begins_with(PREFIX):
		return false
	var body := code_str.substr(PREFIX.length())
	var colon := body.find(":")
	if colon != 8 or colon >= body.length() - 2:
		return false
	var claimed_chk := body.substr(0, 8).to_lower()
	var b64 := body.substr(9)
	return ForgeSchema.sha256_prefix(b64.to_utf8_buffer(), 8) == claimed_chk


static func _to_compact_dict(bp: Dictionary) -> Dictionary:
	return {
		"v": int(bp["v"]),
		"m": str(bp["mode"]),
		"t": str(bp["title"]),
		"a": str(bp["author"]),
		"q": str(bp["quote"]),
		"s": bp["start"],
		"g": bp["goal"],
		"f": bp["floors"],
		"w": bp["walls"],
		"ar": bp["artifacts"],
		"p": bp["pillars"],
		"l": bp["lanterns"],
		"tr": bp["trees"],
		"sc": bp["secret"],
		"ex": bp["extra"],
		"av": [
			1 if bool(bp["author_verified"]) else 0,
			int(bp["author_actions"]),
			int(bp["author_time_ms"]),
			1 if bool(bp["author_secret_cleared"]) else 0,
			str(bp["verified_hash"]),
			str(bp["bench_seal"]),
		],
	}


static func _from_compact_dict(d: Dictionary) -> Dictionary:
	var av: Variant = d.get("av", [])
	var av_arr: Array = av if typeof(av) == TYPE_ARRAY else []
	var has_av := av_arr.size() >= 6
	var raw_vh: Variant = av_arr[4] if has_av else ""
	var raw_bs: Variant = av_arr[5] if has_av else ""
	var vh_str := str(raw_vh) if typeof(raw_vh) == TYPE_STRING else ""
	var bs_str := str(raw_bs) if typeof(raw_bs) == TYPE_STRING else ""
	var imp_id_suffix := vh_str.left(16) if vh_str != "" else ("%08x" % (randi() & 0xFFFFFFFF))
	return {
		"v": ForgeSchema.safe_int(d.get("v", 1), 1),
		"id": "imp_%s" % imp_id_suffix,
		"mode": d.get("m", "grand_synthesis") if typeof(d.get("m", "")) == TYPE_STRING else "grand_synthesis",
		"title": d.get("t", "") if typeof(d.get("t", "")) == TYPE_STRING else "",
		"author": d.get("a", "") if typeof(d.get("a", "")) == TYPE_STRING else "",
		"quote": d.get("q", "") if typeof(d.get("q", "")) == TYPE_STRING else "",
		"start": d.get("s", [480, 448]),
		"goal": d.get("g", [480, 112]),
		"floors": d.get("f", []),
		"walls": d.get("w", []),
		"artifacts": d.get("ar", []),
		"pillars": d.get("p", []),
		"lanterns": d.get("l", []),
		"trees": d.get("tr", []),
		"secret": d.get("sc", []),
		"extra": d.get("ex", {}),
		"author_verified": has_av and ForgeSchema.safe_int(av_arr[0], 0) == 1,
		"author_actions": ForgeSchema.safe_int(av_arr[1], 0) if has_av else 0,
		"author_time_ms": ForgeSchema.safe_int(av_arr[2], 0) if has_av else 0,
		"author_secret_cleared": has_av and ForgeSchema.safe_int(av_arr[3], 0) == 1,
		"verified_hash": vh_str,
		"bench_seal": bs_str,
	}


static func _to_url_b64(bytes: PackedByteArray) -> String:
	var s := Marshalls.raw_to_base64(bytes)
	return s.replace("+", "-").replace("/", "_").replace("=", "")


static func _from_url_b64(s: String) -> PackedByteArray:
	for i in range(s.length()):
		var c := s.unicode_at(i)
		var ok := (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 45 or c == 95
		if not ok:
			return PackedByteArray()
	var std := s.replace("-", "+").replace("_", "/")
	var rem := std.length() % 4
	if rem == 1:
		return PackedByteArray()
	if rem > 0:
		std += "=".repeat(4 - rem)
	return Marshalls.base64_to_raw(std)
