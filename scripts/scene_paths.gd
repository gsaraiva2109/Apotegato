class_name ScenePaths
extends RefCounted
## Caminhos das cenas principais, para trocar de cena sem um arquivo carregar o
## outro por `preload` (a cabana e o andar se referem um ao outro).

const MENU := "res://scenes/ui/main_menu.tscn"
const INTRO := "res://scenes/ui/intro_cutscene.tscn"
const CABIN := "res://scenes/cabin/cabin.tscn"
const FLOOR := "res://scenes/region/floor.tscn"
const ENDING := "res://scenes/ui/ending_screen.tscn"
