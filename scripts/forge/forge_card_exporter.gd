class_name ForgeCardExporter
extends RefCounted
## 《文境造景・Axiom Forge》宣紙燙金「卷軸名片 PNG」匯出器與社群邀請文案生成器

const CARD_DIR := "user://forge_cards"
const CARD_W := 960
const CARD_H := 640


static func build_social_invite_text(bp: Dictionary, axf_code: String) -> String:
	var m_info := ForgeSchema.get_mode_info(str(bp.get("mode", "grand_synthesis")))
	var sec_tag := "｜含隱藏殘頁" if not (bp.get("secret", []) as Array).is_empty() else ""
	var bench := "作者基準 %d 步・%s" % [int(bp.get("author_actions", 0)), ForgeSchema.format_time_ms(int(bp.get("author_time_ms", 0)))]
	return "【文境・方圓｜文境造景】《%s》（%s・作者：%s）\n「%s」\n%s%s\n複製整段貼入遊戲「文境造景 → 貼上匯入」即可挑戰：\n%s" % [
		str(bp.get("title", "未命名庭院")),
		str(m_info["name"]),
		str(bp.get("author", "旅人")),
		str(bp.get("quote", "")),
		bench,
		sec_tag,
		axf_code,
	]


static func _safe_filename(raw: String) -> String:
	var out := ""
	for i in range(raw.length()):
		var ch := raw[i]
		if ch in ["\\", "/", ":", "*", "?", "\"", "<", ">", "|", " "]:
			out += "_"
		else:
			out += ch
	var trimmed := out.strip_edges()
	return trimmed if trimmed != "" else "axiom_card"


## 透過離屏 SubViewport 將當前庭院截圖與正體楷書題款、篆印、作者基準與短碼合繪為高畫質 960x640 卷軸名片 PNG
static func export_scroll_card(host: Node, vp: Viewport, raw_bp: Dictionary, custom_out_path: String = "", copy_to_clipboard: bool = true) -> Dictionary:
	var bp := ForgeSchema.sanitize_blueprint(raw_bp)
	var enc := ForgeCodec.encode_blueprint(bp, true)
	if not bool(enc["ok"]):
		return {"ok": false, "path": "", "invite": "", "msg": str(enc["msg"])}
	var axf_code: String = str(enc["code"])
	var invite := build_social_invite_text(bp, axf_code)

	var shot_img: Image = null
	if vp != null and vp.get_texture() != null:
		shot_img = vp.get_texture().get_image()
	if shot_img == null or shot_img.is_empty():
		shot_img = Image.create(880, 440, false, Image.FORMAT_RGBA8)
		shot_img.fill(Color("#DCE7E3"))

	var out_path := custom_out_path.strip_edges()
	if out_path == "":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CARD_DIR))
		var stamp := Time.get_unix_time_from_system()
		out_path = ProjectSettings.globalize_path(CARD_DIR).path_join("%s_%d_card.png" % [_safe_filename(str(bp["title"])), stamp])

	var svp := SubViewport.new()
	svp.size = Vector2i(CARD_W, CARD_H)
	svp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svp.transparent_bg = false

	var root := Control.new()
	root.size = Vector2(CARD_W, CARD_H)
	svp.add_child(root)

	# 宣紙底色與雙層燙金外框
	var bg := ColorRect.new()
	bg.size = Vector2(CARD_W, CARD_H)
	bg.color = Color("#F7F2E6")
	root.add_child(bg)

	var frame_outer := Panel.new()
	frame_outer.position = Vector2(14, 14)
	frame_outer.size = Vector2(CARD_W - 28, CARD_H - 28)
	frame_outer.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.99, 0.982, 0.955, 0.98), UiStyleKit.GOLD, 0, 0, 14))
	root.add_child(frame_outer)

	var frame_inner := Panel.new()
	frame_inner.position = Vector2(22, 22)
	frame_inner.size = Vector2(CARD_W - 44, CARD_H - 44)
	frame_inner.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0, 0, 0, 0), Color(0.75, 0.57, 0.30, 0.32), 0, 0, 10))
	root.add_child(frame_inner)

	var m_info := ForgeSchema.get_mode_info(str(bp["mode"]))

	# 頂部題款列
	var top_row := HBoxContainer.new()
	top_row.position = Vector2(40, 26)
	top_row.size = Vector2(CARD_W - 80, 62)
	top_row.add_theme_constant_override("separation", 14)
	top_row.add_child(UiStyleKit.make_seal(str(m_info["seal"]), 40, UiStyleKit.ACCENT))

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 1)
	var t_lbl := Label.new()
	t_lbl.text = "《%s》" % str(bp["title"])
	t_lbl.add_theme_font_override("font", FontKit.kai())
	t_lbl.add_theme_font_size_override("font_size", 28)
	t_lbl.add_theme_color_override("font_color", UiStyleKit.INK)
	title_v.add_child(t_lbl)
	var q_lbl := FontKit.make_label("「%s」　—　%s・作者：%s" % [str(bp["quote"]), str(m_info["name"]), str(bp["author"])], 13, UiStyleKit.INK_SUB, true)
	title_v.add_child(q_lbl)
	top_row.add_child(title_v)

	var brand_v := VBoxContainer.new()
	brand_v.alignment = BoxContainer.ALIGNMENT_CENTER
	var b1 := Label.new()
	b1.text = "文境・方圓"
	b1.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b1.add_theme_font_override("font", FontKit.kai())
	b1.add_theme_font_size_override("font_size", 18)
	b1.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP)
	brand_v.add_child(b1)
	var b2 := FontKit.make_label("AXIOM FORGE 卷軸名片", 10, UiStyleKit.INK_SUB, false)
	b2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	brand_v.add_child(b2)
	top_row.add_child(brand_v)
	root.add_child(top_row)

	# 中央庭院實景畫幅（典雅暖金宣紙畫框，上下維持對稱 12px 留白）
	var pic_frame := PanelContainer.new()
	pic_frame.position = Vector2(40, 102)
	pic_frame.size = Vector2(CARD_W - 80, 426)
	pic_frame.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color("#EBE1CA"), UiStyleKit.GOLD, 3, 3, 8))
	var tex_rect := TextureRect.new()
	tex_rect.texture = ImageTexture.create_from_image(shot_img)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pic_frame.add_child(tex_rect)
	root.add_child(pic_frame)

	# 底部作者親證基準與離線分享短碼條
	var bot_v := VBoxContainer.new()
	bot_v.position = Vector2(40, 542)
	bot_v.size = Vector2(CARD_W - 80, 68)
	bot_v.add_theme_constant_override("separation", 4)

	var sec_str := ""
	if not (bp.get("secret", []) as Array).is_empty():
		sec_str = "　｜　◆ 作者親證隱藏殘頁" if bool(bp.get("author_secret_cleared", false)) else "　｜　◇ 內藏隱藏殘頁待尋"
	var bench_lbl := Label.new()
	bench_lbl.text = "作者親證基準：%d 步・%s%s　｜　歡迎匯入挑戰「青出於藍」紀錄" % [
		int(bp["author_actions"]), ForgeSchema.format_time_ms(int(bp["author_time_ms"])), sec_str
	]
	bench_lbl.add_theme_font_override("font", FontKit.kai())
	bench_lbl.add_theme_font_size_override("font_size", 15)
	bench_lbl.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
	bot_v.add_child(bench_lbl)

	var code_preview := axf_code if axf_code.length() <= 68 else (axf_code.left(64) + "……")
	var code_lbl := FontKit.make_label("離線短碼前綴：%s　｜　請搭配附文完整 AXF1 短碼於「文境造景」匯入挑戰" % code_preview, 11, UiStyleKit.INK_SUB, false)
	bot_v.add_child(code_lbl)
	root.add_child(bot_v)

	if host == null or not is_instance_valid(host) or not host.is_inside_tree():
		svp.queue_free()
		return {"ok": false, "path": out_path, "invite": invite, "msg": "卷軸名片離屏擷取環境已中斷，請重試。"}
	host.add_child(svp)
	await host.get_tree().process_frame
	if not is_instance_valid(svp) or not is_instance_valid(host) or not host.is_inside_tree():
		if is_instance_valid(svp):
			svp.queue_free()
		return {"ok": false, "path": out_path, "invite": invite, "msg": "卷軸名片離屏擷取已取消。"}
	await host.get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not is_instance_valid(svp):
		return {"ok": false, "path": out_path, "invite": invite, "msg": "卷軸名片離屏擷取失敗，請重試。"}
	var card_tex := svp.get_texture()
	var card_img: Image = card_tex.get_image() if card_tex != null else null
	svp.queue_free()
	if card_img == null or card_img.is_empty():
		return {"ok": false, "path": out_path, "invite": invite, "msg": "卷軸名片離屏擷取失敗，請重試。"}

	var save_err := card_img.save_png(out_path)
	if save_err != OK:
		return {"ok": false, "path": out_path, "invite": invite, "msg": "卷軸名片存檔失敗（錯誤碼 %d）。" % save_err}

	if copy_to_clipboard:
		DisplayServer.clipboard_set(invite)
	return {
		"ok": true,
		"path": out_path,
		"invite": invite,
		"msg": "已匯出卷軸名片 PNG 並複製完整社群邀請文案至剪貼簿！",
	}
