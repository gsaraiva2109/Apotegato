class_name IntroTimeline
extends RefCounted
## Roteiro da cutscene de abertura, em segundos. É lógica pura: dado o instante
## `t` desde o começo, diz onde estão o gato e o portal e quão escuros ou claros
## estão os fades. Quem desenha (`scenes/ui/intro_cutscene.gd`) só pergunta aqui.
##
## Cena, em pixels de 320 x 180 (a cena amplia 3 vezes): o Mingau anda pela
## calçada diante da Unifor, um portal se abre à direita, aparece um "!" sobre
## ele, e o gato salta no portal. A tela clareia num lampejo, o portal fecha e a
## imagem escurece.

## O que o gato está fazendo.
enum CatPose { WALK, IDLE, CROUCH, AIR, GONE }

## Duração total da cena.
const TOTAL := 9.0

## A tela sai do preto no começo.
const FADE_IN_SECONDS := 0.5

## Posição do centro do gato ao entrar (fora da tela, à esquerda).
const CAT_START_X := -1.0
## Onde o gato para para olhar o portal.
const CAT_STOP_X := 195.0
## Altura dos pés do gato (a calçada).
const CAT_GROUND_Y := 148.0
## Velocidade da caminhada, em pixels por segundo.
const WALK_SPEED := 104.0
const WALK_START := 0.4

## O portal abre.
const PORTAL_OPEN_START := 2.0
const PORTAL_OPEN_END := 2.7
## Centro do portal.
const PORTAL_POSITION := Vector2(252, 128)

## O "!" aparece sobre o gato.
const ALERT_START := 2.7

## O gato se agacha um instante e salta no portal.
const CROUCH_SECONDS := 0.15
const JUMP_START := 5.1
const JUMP_SECONDS := 0.85
const JUMP_HEIGHT := 24.0
## Em que ponto do salto (0 a 1) o gato começa a encolher dentro do portal.
const SHRINK_FROM := 0.7

## Lampejo de luz depois que o gato some.
const FLASH_START := 5.95
const FLASH_PEAK := 6.4
const FLASH_END := 6.85
const FLASH_MAX_ALPHA := 0.85
## Com "reduzir efeitos visuais", o lampejo é só um brilho suave.
const FLASH_REDUCED_ALPHA := 0.25

## O portal fecha.
const PORTAL_CLOSE_START := 6.85
const PORTAL_CLOSE_END := 7.5

## A tela escurece até o fim.
const FADE_OUT_START := 8.0


## Se a cena já acabou.
static func is_finished(t: float) -> bool:
	return t >= TOTAL


## Instante em que o gato termina de andar e para.
static func walk_end() -> float:
	return WALK_START + (CAT_STOP_X - CAT_START_X) / WALK_SPEED


static func jump_end() -> float:
	return JUMP_START + JUMP_SECONDS


## Pose do gato no instante `t`.
static func cat_pose(t: float) -> CatPose:
	if t >= jump_end():
		return CatPose.GONE
	if t >= JUMP_START:
		return CatPose.AIR
	if t >= JUMP_START - CROUCH_SECONDS:
		return CatPose.CROUCH
	if t < WALK_START:
		return CatPose.GONE if t < 0.0 else CatPose.WALK
	if t < walk_end():
		return CatPose.WALK
	return CatPose.IDLE


## Posição x do centro do gato no instante `t`.
static func cat_x(t: float) -> float:
	if t >= JUMP_START:
		var u := jump_progress(t)
		return lerpf(CAT_STOP_X, PORTAL_POSITION.x - 6.0, u)
	var walked := clampf(t - WALK_START, 0.0, walk_end() - WALK_START)
	return CAT_START_X + walked * WALK_SPEED


## Quanto o gato está acima da calçada (pixels), no arco do salto.
static func cat_lift(t: float) -> float:
	if t < JUMP_START or t >= jump_end():
		return 0.0
	var u := jump_progress(t)
	return 4.0 * JUMP_HEIGHT * u * (1.0 - u)


## Escala do gato: 1, e encolhe ao entrar no portal.
static func cat_scale(t: float) -> float:
	if t < JUMP_START:
		return 1.0
	var u := jump_progress(t)
	if u <= SHRINK_FROM:
		return 1.0
	return clampf(1.0 - (u - SHRINK_FROM) / (1.0 - SHRINK_FROM), 0.0, 1.0)


## Andamento do salto, de 0 a 1.
static func jump_progress(t: float) -> float:
	return clampf((t - JUMP_START) / JUMP_SECONDS, 0.0, 1.0)


## Escala do portal: 0 fechado, 1 aberto.
static func portal_scale(t: float) -> float:
	if t < PORTAL_OPEN_START:
		return 0.0
	if t < PORTAL_OPEN_END:
		var u := (t - PORTAL_OPEN_START) / (PORTAL_OPEN_END - PORTAL_OPEN_START)
		return smoothstep(0.0, 1.0, u)
	if t < PORTAL_CLOSE_START:
		return 1.0
	if t < PORTAL_CLOSE_END:
		var u := (t - PORTAL_CLOSE_START) / (PORTAL_CLOSE_END - PORTAL_CLOSE_START)
		return 1.0 - smoothstep(0.0, 1.0, u)
	return 0.0


## Se o "!" está sobre o gato.
static func alert_visible(t: float) -> bool:
	return t >= ALERT_START and t < JUMP_START - CROUCH_SECONDS


## Opacidade do lampejo branco.
static func flash_alpha(t: float, reduced: bool = false) -> float:
	if t <= FLASH_START or t >= FLASH_END:
		return 0.0
	var peak := FLASH_REDUCED_ALPHA if reduced else FLASH_MAX_ALPHA
	if t < FLASH_PEAK:
		return peak * smoothstep(FLASH_START, FLASH_PEAK, t)
	return peak * (1.0 - smoothstep(FLASH_PEAK, FLASH_END, t))


## Opacidade do preto por cima: começa fechado, abre e fecha de novo no fim.
static func fade_alpha(t: float) -> float:
	if t < FADE_IN_SECONDS:
		return 1.0 - clampf(t / FADE_IN_SECONDS, 0.0, 1.0)
	if t >= FADE_OUT_START:
		return clampf((t - FADE_OUT_START) / (TOTAL - FADE_OUT_START), 0.0, 1.0)
	return 0.0
