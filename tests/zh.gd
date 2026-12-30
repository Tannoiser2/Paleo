extends SceneTree
## godot --headless --path . -s tests/zh.gd
## 检查中文牌文、卡面、跨卡条件和提交物资时使用的内部键。
var failures := 0


func check(ok: bool, context: String) -> void:
	if not ok:
		failures += 1
		printerr(context)


func _init() -> void:
	Lingua.imposta("zh_CN")
	var engine := Motore.new()
	root.add_child(engine)
	var cards := Dati.carte()
	var foreign := RegEx.new()
	foreign.compile("[A-Za-zÀ-ÿ]{2,}")
	var names := {}
	var n := 0
	UI.carica_font()
	check(cards.size() == 222, "卡牌数量不符")
	for id in cards:
		var c: Dictionary = cards[id]
		names[c["chiave"]] = true
		check(UI.carta_tex(id) != null and UI.dorso_tex(int(c["dorso"])) != null, "缺少图像 %d" % id)
		check(not c["spiegazione"] or Spiegazioni.testo(id) != "", "缺少说明 %d" % id)
		var desc := engine.descrivi_carta(id) + Spiegazioni.testo(id)
		check(desc != "", "没有牌文 %d" % id)
		var text: String = c["nome"] + desc + engine._nome_dorso(id)
		check(foreign.search(text) == null, "牌文未翻译 %d %s" % [id, text])
		for ch in text:
			if ch != "\n":
				check(UI.font_testo.has_char(ch.unicode_at(0)), "字体缺字 %s" % ch)
		n += c["opzioni"].size() + c["notte"].size()
	for id in cards:
		var c: Dictionary = cards[id]
		for op in c["opzioni"] + c["notte"]:
			for cond in op["cond"]:
				if ":" in cond:
					for key in cond.get_slice(":", 1).split("|"):
						check(names.has(key), "无效的前置卡牌 %s" % key)
		for product in c["deposito"].values():
			for rule in product:
				for key in rule["fonti"]:
					check(names.has(key), "无效的来源 %s" % key)
		if c["distruggi_alla_scoperta"] != "":
			check(names.has(c["distruggi_alla_scoperta"]), "无效的任务 %d" % id)
	for m in Dati.MODULI.values():
		check(m["nome"] == cards[m["missione"]]["nome"], "任务名称不符 %s" % m["nome"])
	engine.attesa = [128, 236]
	for id in [123, 67, 121]:
		check(engine._deposito_possibile("cibo", cards[id]["chiave"]) == 128, "欧鲁的愿望 %d" % id)
	for id in [148, 151, 157]:
		check(engine._deposito_possibile("cibo", cards[id]["chiave"]) == 236, "治疗莓果 %d" % id)
	check(engine._deposito_possibile("cibo", cards[147]["chiave"]) == -1, "小莓不应用于治疗")
	engine.giocatori = [{"gruppo": [223, 226, 229, 230]}]
	engine.cimitero = [111, 119, 146]
	for id in [99, 113, 127, 140, 165, 183, 225, 231, 240]:
		check(engine._cond_ok(cards[id]["opzioni"][0]["cond"], [0]), "条件判定失败 %d" % id)
	print("已检查 %d 张卡牌、%d 个行动，发现 %d 处问题。" % [cards.size(), n, failures])
	quit(1 if failures else 0)
