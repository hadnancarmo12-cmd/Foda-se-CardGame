extends ScreenBase

const COPY := {
	"jogar_online": {
		"title": "JOGAR ONLINE",
		"body": "Salas online entram na Etapa 5. Este aparelho ainda não está ligado a um servidor público, então não há lista de partidas nem jogadores para mostrar.",
	},
	"criar_sala": {
		"title": "CRIAR SALA",
		"body": "A criação de sala entra na Etapa 5. Ainda não existe código de convite nem anfitrião de mesa neste aplicativo.",
	},
	"entrar_codigo": {
		"title": "ENTRAR COM CÓDIGO",
		"body": "A entrada por código entra na Etapa 5. Nenhum código é aceito agora, porque o servidor de salas ainda não foi ligado.",
	},
	"bots": {
		"title": "JOGAR CONTRA BOTS",
		"body": "Os bots entram na Etapa 8. Esta tela não inicia uma partida simulada.",
	},
	"emotes": {
		"title": "COLEÇÃO DE EMOTES",
		"body": "A coleção de emotes entra na Etapa 6. Ainda não há emotes desbloqueados para exibir.",
	},
	"estatisticas": {
		"title": "ESTATÍSTICAS",
		"body": "As estatísticas entram na Etapa 8. Este aparelho ainda não registrou partidas, vitórias ou eliminações.",
	},
}

func _ready() -> void:
	super._ready()
	add_back_button()
	var info: Dictionary = COPY.get(Router.pending_id, {
		"title": "INDISPONÍVEL",
		"body": "Este destino ainda não tem sistema ligado.",
	})
	add_title(str(info["title"]))
	var panel := UiKit.panel()
	panel.name = "PendingPanel"
	panel.anchor_left = 0.10
	panel.anchor_right = 0.90
	panel.anchor_top = 0.32
	panel.anchor_bottom = 0.72
	panel.offset_left = 0
	panel.offset_right = 0
	panel.offset_top = 0
	panel.offset_bottom = 0
	add_child(panel)
	var body := UiKit.label(str(info["body"]), 30)
	body.name = "PendingBody"
	body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel.add_child(body)
