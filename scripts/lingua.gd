class_name Lingua
## Il catalogo italiano è nei sorgenti. Le altre lingue sostituiscono solo i testi.
const PREFERENZE := "user://lingua.cfg"
const BASE := "it"
static var elenco: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://locales/index.json"))
static var codice := BASE
static var _catalogo := {}


static func inizializza() -> void:
	var cfg := ConfigFile.new()
	var lingua := TranslationServer.get_locale()
	if cfg.load(PREFERENZE) == OK:
		lingua = cfg.get_value("ui", "lingua", lingua)
	imposta(lingua)


static func disponibile(lingua: String) -> String:
	lingua = lingua.replace("-", "_")
	if elenco.has(lingua):
		return lingua
	var base := lingua.get_slice("_", 0)
	for id in elenco:
		if id.get_slice("_", 0) == base:
			return id
	return BASE


## Si cambia lingua dal menu, mai nel mezzo di una partita.
static func imposta(lingua: String, salva := false) -> void:
	codice = disponibile(lingua)
	_catalogo = {}
	if codice != BASE:
		var path := "res://locales/%s.json" % codice
		var catalogo = JSON.parse_string(FileAccess.get_file_as_string(path))
		if catalogo is Dictionary:
			_catalogo = catalogo
		else:
			push_warning("Catalogo non valido: " + path)
			codice = BASE
	TranslationServer.set_locale(codice)
	Dati.aggiorna_lingua()
	if salva:
		var cfg := ConfigFile.new()
		cfg.set_value("ui", "lingua", codice)
		if cfg.save(PREFERENZE) != OK:
			push_warning("Impossibile salvare la lingua.")


static func t(italiano: String) -> String:
	return _catalogo.get("messaggi", {}).get(italiano, italiano)


static func quantita(singolare: String, plurale: String, n: int) -> String:
	return t(singolare if n == 1 else plurale) % n


static func carta(id: int, nome: String) -> String:
	return _catalogo.get("carte", {}).get(str(id), nome)


static func spiegazione(id: int, testo: String) -> String:
	return _catalogo.get("spiegazioni", {}).get(str(id), testo)


static func regole(italiano: String) -> String:
	var righe: Array = _catalogo.get("regole", [])
	return italiano if righe.is_empty() else "\n".join(righe)
