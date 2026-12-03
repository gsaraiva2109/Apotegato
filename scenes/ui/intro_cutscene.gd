class_name IntroCutscene
extends Control
## Abertura de um jogo novo: o Mingau anda diante da Unifor, um portal se abre e
## ele salta nele. A cena é montada com a arte do jogo (nada de vídeo), em
## 320 x 180 ampliados 3 vezes, e o roteiro está em `scripts/intro_timeline.gd`.
## Dá para pular com qualquer ação de confirmar, cancelar, pausar ou com um
## clique. Ao acabar, ou ao pular, abre a cabana.

## Emitido uma vez, quando a cena termina ou é pulada.
signal finished

## Quanto a arte de 320 x 180 é ampliada.
const ART_SCALE := 3.0
## A altura do jogo (544) é um pouco maior que a da arte (540).
const ART_OFFSET := Vector2(0, 2)
## Os primeiros instantes ignoram o pulo, para o toque que abriu a cena não pulá-la.
const MIN_SKIP_SECONDS := 0.3
## A dica de pular aparece depois disso.
const HINT_DELAY := 1.0
## Quanto o brilho do portal pulsa, em fração da opacidade.
const GLOW_PULSE := 0.12
const GLOW_ALPHA := 0.55
## Quadros por segundo do portal.
const PORTAL_FPS := 7.5
## Linha da folha do Mingau virado para a direita (leste).
const EAST_ROW := 2
## Ações que pulam a cena.
const SKIP_ACTIONS: Array[StringName] = [&"interact", &"ui_accept", &"ui_cancel", &"pause"]

## Cena aberta ao terminar. Só muda nos testes.
var next_scene_path := ScenePaths.CABIN
## Se abre a próxima cena ao terminar. Só muda nos testes.
var change_scene_on_finish := true
## Segundos desde o começo.
var elapsed := 0.0

var _done := false

@onready var _cat: Sprite2D = $World/Cat
@onready var _shadow: Polygon2D = $World/Shadow
@onready var _portal: Sprite2D = $World/Portal
@onready var _glow: Sprite2D = $World/Glow
@onready var _alert: Sprite2D = $World/Alert
@onready var _flash: ColorRect = $Flash
@onready var _fade: ColorRect = $Fade
@onready var _hint: Label = $Hint
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	_install_cat_art()
	_refresh_hint()
	InputSettings.bindings_changed.connect(_refresh_hint)
	InputSettings.device_changed.connect(_refresh_hint)
	_apply(0.0)
	# A música da abertura toma o lugar da do menu, no mesmo barramento (volume e
	# mudo das opções valem).
	Music.stop()
	_music.play()


func _process(delta: float) -> void:
	if _done:
		return
	elapsed += delta
	_apply(elapsed)
	if IntroTimeline.is_finished(elapsed):
		finish()


func _unhandled_input(event: InputEvent) -> void:
	if _done or elapsed < MIN_SKIP_SECONDS:
		return
	if is_skip_event(event):
		get_viewport().set_input_as_handled()
		finish()


## Se o evento pede para pular a cena.
static func is_skip_event(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return (event as InputEventMouseButton).pressed
	for action in SKIP_ACTIONS:
		if event.is_action_pressed(action):
			return true
	return false


## Encerra a cena (fim natural ou pulo) e abre a próxima.
func finish() -> void:
	if _done:
		return
	_done = true
	_music.stop()
	finished.emit()
	if change_scene_on_finish:
		get_tree().change_scene_to_file(next_scene_path)


## Se a cena já terminou ou foi pulada.
func is_done() -> bool:
	return _done


## Posiciona tudo como no instante `t` (segundos). Público para os testes.
func apply_time(t: float) -> void:
	_apply(t)


func _apply(t: float) -> void:
	_apply_cat(t)
	_apply_portal(t)
	_alert.visible = IntroTimeline.alert_visible(t)
	_alert.position = Vector2(IntroTimeline.cat_x(t) + 6.0, IntroTimeline.CAT_GROUND_Y - 44.0)
	_flash.color.a = IntroTimeline.flash_alpha(t, AudioSettings.reduce_effects)
	_fade.color.a = IntroTimeline.fade_alpha(t)
	_hint.visible = t >= HINT_DELAY and t < IntroTimeline.FADE_OUT_START


func _apply_cat(t: float) -> void:
	var pose := IntroTimeline.cat_pose(t)
	var visible_cat := pose != IntroTimeline.CatPose.GONE
	_cat.visible = visible_cat
	_shadow.visible = visible_cat
	if not visible_cat:
		return
	var x := IntroTimeline.cat_x(t)
	var lift := IntroTimeline.cat_lift(t)
	var scale_factor := IntroTimeline.cat_scale(t)
	_cat.position = Vector2(x, _cat_center_y(lift, scale_factor))
	_cat.scale = Vector2.ONE * scale_factor
	_shadow.position = Vector2(x, IntroTimeline.CAT_GROUND_Y + 2.0)
	_shadow.scale = Vector2.ONE * scale_factor * (1.0 - lift / 90.0)
	var column := MingauSprites.IDLE_FRAME
	match pose:
		IntroTimeline.CatPose.WALK:
			column = MingauSprites.walk_frame(t - IntroTimeline.WALK_START)
		IntroTimeline.CatPose.CROUCH:
			column = MingauSprites.WINDUP_FRAME
	if _cat.hframes > 1:
		_cat.frame = EAST_ROW * MingauSprites.COLUMNS + column


## Y do centro do sprite para os pés ficarem em `CAT_GROUND_Y - lift`.
func _cat_center_y(lift: float, scale_factor: float) -> float:
	var half := _cat_cell_height() / 2.0
	# Entre o pé e a borda de baixo da célula sobram uns 4,5 pixels.
	var feet_to_center := half - 4.5
	return IntroTimeline.CAT_GROUND_Y - lift - feet_to_center * scale_factor


func _cat_cell_height() -> float:
	if _cat.texture == null:
		return float(MingauSprites.CELL_SIZE.y)
	return float(_cat.texture.get_height()) / float(maxi(_cat.vframes, 1))


func _apply_portal(t: float) -> void:
	var portal_scale := IntroTimeline.portal_scale(t)
	_portal.visible = portal_scale > 0.0
	_glow.visible = portal_scale > 0.0
	if not _portal.visible:
		return
	_portal.scale = Vector2.ONE * portal_scale
	_portal.frame = int(t * PORTAL_FPS) % _portal.hframes
	var pulse := 0.0
	if not AudioSettings.reduce_effects:
		pulse = sin(t * 4.0) * GLOW_PULSE
	_glow.scale = Vector2.ONE * (0.4 + 0.6 * portal_scale)
	_glow.modulate.a = GLOW_ALPHA * portal_scale * (1.0 + pulse)


## Usa a folha do Mingau se estiver instalada; senão fica o sprite provisório
## (que olha para a esquerda, então é espelhado).
func _install_cat_art() -> void:
	var sheet := MingauSprites.load_sheet()
	if sheet == null:
		_cat.flip_h = true
		return
	_cat.texture = sheet
	_cat.hframes = MingauSprites.COLUMNS
	_cat.vframes = MingauSprites.ROWS
	_cat.flip_h = false


func _refresh_hint() -> void:
	_hint.text = "%s para pular" % InputSettings.prompt_text(&"interact")
