class_name SpriteKit
extends RefCounted
## 精繪 2D 精靈貼圖快取載入器（支援四向行者與九大古器透明 PNG，含旋轉 UV 貼圖繪製與無頭模式安全回退）

static var _cache: Dictionary = {}
static var _tiled_mesh_cache: Dictionary = {}
const MAX_TILED_MESH_CACHE := 512


static func get_tex(key: String) -> Texture2D:
	if _cache.has(key):
		return _cache[key] as Texture2D
	var path := "res://assets/sprites/%s.png" % key
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is Texture2D:
			tex = res as Texture2D
	_cache[key] = tex
	return tex


static func resolve_artifact_sprite_key(art: Dictionary) -> String:
	var aid: String = str(art.get("id", ""))
	var shape: String = str(art.get("shape", ""))
	var kind: String = str(art.get("kind", ""))
	if aid == "gui" or shape == "circle" and aid.begins_with("gui"):
		return "art_gui"
	if aid == "ju":
		return "art_ju"
	if aid == "well_orb" or shape == "orb":
		return "art_well_orb"
	if aid.begins_with("flower") or shape == "block":
		return "art_flower"
	if aid.begins_with("taiji") or shape == "stamp_block":
		return "art_taiji"
	if aid.begins_with("leaf") or shape == "ginkgo_leaf":
		return "art_leaf"
	if aid.begins_with("pylon") or shape == "jade_pylon":
		return "art_pylon"
	if aid.begins_with("pier") or shape == "tide_pier":
		return "art_pier"
	if aid.begins_with("censer") or kind == "censer" or shape == "censer":
		return "art_censer"
	if shape == "circle":
		return "art_gui"
	return ""


static func resolve_carried_sprite_key(icon_id: String) -> String:
	if icon_id == "gui":
		return "art_gui"
	if icon_id == "ju":
		return "art_ju"
	if icon_id == "well_orb":
		return "art_well_orb"
	if icon_id.begins_with("flower"):
		return "art_flower"
	if icon_id.begins_with("taiji") or icon_id.begins_with("stamp"):
		return "art_taiji"
	if icon_id.begins_with("leaf"):
		return "art_leaf"
	if icon_id.begins_with("pylon"):
		return "art_pylon"
	if icon_id.begins_with("pier"):
		return "art_pier"
	if icon_id.begins_with("censer"):
		return "art_censer"
	return ""


## 在不破壞 CourtyardWorld 世界相機矩陣的前提下，直接以 UV 四邊形繪製可旋轉／可鏡射／可伸縮之透明精靈
static func draw_sprite_quad(
	canvas: CanvasItem,
	tex: Texture2D,
	center: Vector2,
	size: Vector2,
	rot: float = 0.0,
	flip_x: bool = false,
	modulate: Color = Color.WHITE
) -> void:
	if tex == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var pts := PackedVector2Array([
		center + Vector2(-hx, -hy).rotated(rot),
		center + Vector2(hx, -hy).rotated(rot),
		center + Vector2(hx, hy).rotated(rot),
		center + Vector2(-hx, hy).rotated(rot),
	])
	var u0 := 1.0 if flip_x else 0.0
	var u1 := 0.0 if flip_x else 1.0
	var uvs := PackedVector2Array([
		Vector2(u0, 0.0),
		Vector2(u1, 0.0),
		Vector2(u1, 1.0),
		Vector2(u0, 1.0),
	])
	var cols := PackedColorArray([modulate, modulate, modulate, modulate])
	canvas.draw_polygon(pts, cols, uvs, tex)


## 在任意矩形區域內無縫平鋪紋理（預烘焙為單一 ArrayMesh，單次 draw_mesh 呼叫零每幀迴圈與配置）
static func draw_tiled_rect(canvas: CanvasItem, tex: Texture2D, rect: Rect2, tile_size: float, modulate: Color) -> void:
	if tex == null or rect.size.x <= 1.0 or rect.size.y <= 1.0 or tile_size <= 0.0:
		return
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	if tw <= 0.0 or th <= 0.0:
		return
	var key := "%.1f,%.1f,%.1f,%.1f|%.1f" % [rect.position.x, rect.position.y, rect.size.x, rect.size.y, tile_size]
	var mesh: ArrayMesh = _tiled_mesh_cache.get(key, null)
	if mesh == null:
		var verts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var y := rect.position.y
		while y < rect.end.y:
			var seg_h := minf(tile_size, rect.end.y - y)
			var v1 := seg_h / tile_size
			var x := rect.position.x
			while x < rect.end.x:
				var seg_w := minf(tile_size, rect.end.x - x)
				var u1 := seg_w / tile_size
				var p0 := Vector2(x, y)
				var p1 := Vector2(x + seg_w, y)
				var p2 := Vector2(x + seg_w, y + seg_h)
				var p3 := Vector2(x, y + seg_h)
				verts.append(p0); verts.append(p1); verts.append(p2)
				verts.append(p0); verts.append(p2); verts.append(p3)
				uvs.append(Vector2(0.0, 0.0)); uvs.append(Vector2(u1, 0.0)); uvs.append(Vector2(u1, v1))
				uvs.append(Vector2(0.0, 0.0)); uvs.append(Vector2(u1, v1)); uvs.append(Vector2(0.0, v1))
				x += tile_size
			y += tile_size
		mesh = ArrayMesh.new()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if _tiled_mesh_cache.size() >= MAX_TILED_MESH_CACHE:
			_tiled_mesh_cache.clear()
		_tiled_mesh_cache[key] = mesh
	canvas.draw_mesh(mesh, tex, Transform2D.IDENTITY, modulate)
