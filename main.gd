extends Control
# Memória das Cores (Sequência) - Godot 4
# Controle: mouse/toque nos 4 painéis coloridos.
# Vence: completar a rodada 6. Perde: clicar na cor errada.

const NOME = "Mirella Santana Santos"
const PROTOCOLO = "SAEP-JOG-1RZH3K"
const META = 6
const VIDAS = 1

var cores = [Color.RED, Color.GREEN, Color.BLUE, Color.YELLOW]
var botoes = []
var seq = []          # sequência sorteada (array)
var pos = 0           # posição atual que o jogador deve acertar
var rodada = 0
var aceita = false    # false = cliques bloqueados
var vel = 0.6         # tempo que cada cor fica acesa
var vidas = VIDAS

var tela_menu
var tela_jogo
var tela_fim
var lbl_hud
var lbl_aviso
var lbl_fim

func _ready():
    set_anchors_preset(Control.PRESET_FULL_RECT)

    # Fundo limpo
    var fundo = ColorRect.new()
    fundo.color = Color(0.09, 0.10, 0.16)
    fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(fundo)

    # ---------- TELA 1: MENU ----------
    tela_menu = _nova_tela()
    _label(tela_menu, "MEMÓRIA DAS CORES", 32)
    _label(tela_menu, "Repita a sequência até a rodada %d" % META, 16)
    _label(tela_menu, "Aluna: " + NOME, 16)
    _label(tela_menu, "Protocolo: " + PROTOCOLO, 16)
    _botao(tela_menu, "JOGAR", _iniciar)

    # ---------- TELA 2: JOGO ----------
    tela_jogo = _nova_tela()
    lbl_hud = _label(tela_jogo, "", 18)          # HUD no topo
    lbl_aviso = _label(tela_jogo, "", 18)        # aviso visual
    var moldura = PanelContainer.new()           # borda da área jogável
    var estilo = StyleBoxFlat.new()
    estilo.bg_color = Color(0.13, 0.14, 0.22)
    estilo.border_color = Color.WHITE
    estilo.set_border_width_all(4)
    estilo.set_corner_radius_all(8)
    estilo.set_content_margin_all(6)
    moldura.add_theme_stylebox_override("panel", estilo)
    tela_jogo.add_child(moldura)
    var grade = GridContainer.new()
    grade.columns = 2
    moldura.add_child(grade)
    for i in 4:
        var b = Button.new()
        b.custom_minimum_size = Vector2(212, 212)
        b.focus_mode = Control.FOCUS_NONE
        b.pressed.connect(_clicou.bind(i))
        grade.add_child(b)
        botoes.append(b)
        _pintar(i, false)

    # ---------- TELA 3: FIM ----------
    tela_fim = _nova_tela()
    lbl_fim = _label(tela_fim, "", 26)
    _botao(tela_fim, "REINICIAR", _iniciar)
    _botao(tela_fim, "MENU", func(): _mostrar(tela_menu))

    _mostrar(tela_menu)

# ---------- Funções auxiliares de interface ----------
func _nova_tela():
    var v = VBoxContainer.new()
    v.set_anchors_preset(Control.PRESET_FULL_RECT)
    v.alignment = BoxContainer.ALIGNMENT_CENTER
    v.add_theme_constant_override("separation", 16)
    add_child(v)
    return v

func _label(pai, txt, tamanho):
    var l = Label.new()
    l.text = txt
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.add_theme_font_size_override("font_size", tamanho)
    pai.add_child(l)
    return l

func _botao(pai, txt, f):
    var b = Button.new()
    b.text = txt
    b.custom_minimum_size = Vector2(200, 56)
    b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    b.pressed.connect(f)
    pai.add_child(b)

func _mostrar(t):
    for x in [tela_menu, tela_jogo, tela_fim]:
        x.visible = (x == t)

func _pintar(i, aceso):
    botoes[i].modulate = cores[i] if aceso else cores[i].darkened(0.55)

# ---------- Lógica do jogo ----------
func _iniciar():
    seq = []
    rodada = 0
    vidas = VIDAS
    lbl_aviso.text = ""
    _mostrar(tela_jogo)
    _proxima_rodada()

func _atualizar_hud():
    lbl_hud.text = "Rodada %d/%d  |  Pontos: %d  |  Vidas: %d" % [rodada, META, (rodada - 1) * 10, vidas]

func _proxima_rodada():
    rodada += 1
    if rodada > META:
        _fim(true)
        return
    seq.append(randi() % 4)
    pos = 0
    # Aumento leve de velocidade na metade da meta (UC 29419)
    vel = 0.6 if rodada <= META / 2 else 0.35
    _atualizar_hud()
    lbl_aviso.text = "Observe a sequência..."
    lbl_aviso.modulate = Color.WHITE
    await _mostrar_seq()

func _mostrar_seq():
    aceita = false  # bloqueia cliques durante a demonstração
    await get_tree().create_timer(0.8).timeout
    for i in seq:
        _pintar(i, true)
        await get_tree().create_timer(vel).timeout
        _pintar(i, false)
        await get_tree().create_timer(0.2).timeout
    lbl_aviso.text = "Sua vez!"
    aceita = true

func _clicou(i):
    if not aceita:
        return
    # compara o clique com a posição atual da sequência
    if i != seq[pos]:
        vidas -= 1
        _atualizar_hud()
        lbl_aviso.text = "ERRADO! Sem vidas!"
        lbl_aviso.modulate = Color.RED
        _fim(false)
        return
    pos += 1
    if pos == seq.size():
        aceita = false
        lbl_aviso.text = "Acertou!"
        lbl_aviso.modulate = Color.GREEN
        await get_tree().create_timer(0.8).timeout
        _proxima_rodada()

func _fim(venceu):
    aceita = false
    if venceu:
        lbl_fim.text = "VITÓRIA!\nVocê completou a rodada %d!" % META
        lbl_fim.modulate = Color.GREEN
    else:
        lbl_fim.text = "GAME OVER\nVocê chegou até a rodada %d" % rodada
        lbl_fim.modulate = Color.RED
    await get_tree().create_timer(0.7).timeout
    _mostrar(tela_fim)
