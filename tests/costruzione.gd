extends SceneTree
## godot --headless --path . -s tests/costruzione.gd

var errori := 0
var inviti := []
var rifiuta := false
var rinuncia := false
var consensi := 0


func verifica(ok: bool, caso: String) -> void:
	if not ok:
		printerr(caso)
		errori += 1


func tavolo(n := 2, casa := 53) -> Motore:
	var m := Motore.new()
	root.add_child(m)
	var gruppi := []
	for p in n:
		gruppi.append({"nome": str(p)})
		m.controllori.append(self)
	await m.prepara({"giocatori": gruppi, "moduli": ["A", "H"], "seme": 125})
	m.risorse = {"cibo": 5, "legno": 2, "pietra": 0}
	for p in n:
		var g: Dictionary = m.giocatori[p]
		g["gruppo"] = [[1, 4], [6, 8], [12, 13]][p]
		g["attrezzi"] = {}
		g["rivelata"] = [casa, 48, 64][p]
		g["risolta"] = false
		g["mazzo"] = [45, 46, 47]
	inviti = range(1, n)
	rifiuta = false
	rinuncia = false
	consensi = 0
	return m


func decide(_m: Motore, p: int, req: Dictionary) -> int:
	var opz: Array = req["opzioni"]
	match req["tipo"]:
		"opzione", "aiutanti":
			return 0
		"consenso":
			consensi += 1
			verifica(p != 0, "Consenso chiesto al costruttore")
			return 1 if rifiuta else 0
		"costruisci":
			var fine := -1
			var zattera := -1
			for k in opz.size():
				if opz[k].has("posto"):
					var j: int = opz[k]["posto"]
					verifica(inviti.has(j), "Invito duplicato o non permesso")
					if inviti.has(j):
						inviti.erase(j)
						return k
				elif opz[k]["x"].is_empty():
					fine = k
				elif opz[k]["x"].get("carta", -1) == 174:
					zattera = k
			return fine if rinuncia or zattera == -1 else zattera
		"destinatario":
			return opz.size() - 1
	verifica(false, "Domanda inattesa " + req["tipo"])
	return 0


func _init() -> void:
	var m := await tavolo()
	await m._risolvi_carta(0)
	verifica(consensi == 1 and m._ha_attrezzo_gruppo(1, "zattera"), "1+1 con torce disponibili")
	verifica(m.risorse.legno == 0 and m.banco_attrezzi.zattera == 3, "Costo e scorta")
	verifica(m.giocatori[1].risolta and m.scarti_scoperti.count(48) == 1, "Una sola azione di aiuto")
	var replica := await tavolo()
	replica.da_rigiocare = m.storia.duplicate()
	await replica._risolvi_carta(0)
	verifica(replica.giocatori == m.giocatori and replica.storia == m.storia and replica.da_rigiocare.is_empty(), "Ripresa")

	m = await tavolo()
	m.giocatori[0].attrezzi.amigdala = 1
	await m._risolvi_carta(0)
	verifica(consensi == 1 and m._ha_attrezzo_gruppo(1, "zattera"), "Aiuto solo per ricevere lo strumento")

	for caso in ["rifiuto", "rinuncia", "senza aiuto", "già risolta", "carte insufficienti"]:
		m = await tavolo()
		rifiuta = caso == "rifiuto"
		rinuncia = caso == "rinuncia"
		if caso == "senza aiuto":
			m.giocatori[1].rivelata = 54
		if caso == "già risolta":
			m.giocatori[1].risolta = true
		if caso == "carte insufficienti":
			m.varianti.lunghe_strade = true
			m.giocatori[1].mazzo = [45]
		if not (rifiuta or rinuncia):
			inviti.clear()
		var prima: Dictionary = m.giocatori[1].duplicate(true)
		await m._risolvi_carta(0)
		verifica(consensi == (1 if rifiuta or rinuncia else 0), caso + " consenso")
		verifica(m.giocatori[1] == prima and m.risorse.legno == 2, caso)

	m = await tavolo(3, 65)
	m.giocatori[0].gruppo = [4, 5]
	m.varianti.lunghe_strade = true
	m.risorse.legno = 4
	await m._risolvi_carta(0)
	verifica(consensi == 2 and m.giocatori[2].attrezzi.get("zattera") == 2, "Due aiuti e due costruzioni")
	verifica(m.scarti_coperti.size() == 4 and m.scarti_scoperti.size() == 3, "Lunghe strade una volta per aiutante")

	m = await tavolo()
	m.banco_attrezzi.torcia = 0
	inviti.clear()
	await m._risolvi_carta(0)
	verifica(consensi == 1 and m._ha_attrezzo_gruppo(1, "zattera"), "Aiuto obbligatorio")

	m = await tavolo()
	m.da_rigiocare = [0, 1] # Prima della modifica: Casa, poi «Basta così».
	await m._risolvi_carta(0)
	verifica(consensi == 0 and m.storia == [0, 1] and not m.giocatori[1].risolta, "Vecchio salvataggio")

	m = await tavolo()
	m.controllori = [IA.new(), IA.new()]
	for g in m.giocatori:
		g.ia = true
	await m._risolvi_carta(0)
	verifica(m.risorse.legno == 0 and m.banco_attrezzi.zattera == 3, "Zattera con IA")
	print("FINE costruzione: %d errori" % errori)
	quit(1 if errori else 0)
