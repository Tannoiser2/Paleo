extends SceneTree
## Verifica che cambiare lingua non alteri né le scelte IA né la ripresa.
var errori := 0


func verifica(ok: bool, messaggio: String) -> void:
	if not ok:
		errori += 1
		printerr(messaggio)


func partita(cfg: Dictionary, lingua: String, storia: Array = []) -> Dictionary:
	Lingua.imposta(lingua)
	var m := Motore.new()
	root.add_child(m)
	var ia := IA.new()
	m.controllori = [ia, ia, ia] if storia.is_empty() else [null, null, null]
	m.da_rigiocare = storia.duplicate()
	await m.prepara(cfg)
	await m.gioca()
	var esito := [m.esito, m.giorno, m.teschi, m.vittorie, m.risorse, m.cimitero]
	verifica(m.esito != "" and m.da_rigiocare.is_empty(), "Partita incompleta")
	m.queue_free()
	return {"esito": esito, "storia": m.storia}


func _init() -> void:
	Lingua.imposta("it")
	var nome: String = Dati.carta(1)["nome"]
	var livello: String = Dati.LIVELLI[0]["nome"]
	verifica(Lingua.disponibile("xx_XX") == "it", "Fallback")
	Lingua.imposta("zh-CN")
	verifica(Lingua.t("Inizia la partita") == "开始游戏", "Menu")
	verifica(Lingua.t("testo assente") == "testo assente", "Traduzione assente")
	verifica(Dati.carta(1)["nome"] == "工匠" and Dati.carta(1)["chiave"] == nome, "Nome carta")
	verifica(Dati.LIVELLI[0]["nome"] != livello, "Livello cinese")
	Lingua.imposta("it")
	verifica(Dati.carta(1)["nome"] == nome and Dati.LIVELLI[0]["nome"] == livello, "Ripristino")
	for k in Dati.LIVELLI.size():
		var cfg := {"giocatori": [{"nome": "A", "ia": true}, {"nome": "B", "ia": true}, {"nome": "C", "ia": true}],
			"moduli": Dati.LIVELLI[k]["moduli"], "seme": 900 + k, "varianti": {"grande_tribu": k % 2 == 0}}
		var it := await partita(cfg, "it")
		var zh := await partita(cfg, "zh_CN")
		verifica(it == zh, "Scelte IA diverse, livello %d" % (k + 1))
		var ripresa := await partita(cfg, "zh_CN" if k % 2 == 0 else "it", it.storia if k % 2 == 0 else zh.storia)
		verifica(it == ripresa, "Ripresa diversa, livello %d" % (k + 1))
		await process_frame
	print("FINE i18n: %d livelli, %d errori" % [Dati.LIVELLI.size(), errori])
	quit(1 if errori else 0)
