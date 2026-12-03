# Como contribuir

Guia rápido para o grupo. Se algo aqui estiver desatualizado, corrija no mesmo PR em que perceber.

## Preparando a máquina

1. **Godot 4.7.2**, versão padrão (não a .NET). Todo mundo na mesma versão evita que o editor reescreva arquivos à toa. É a mesma versão que o CI usa (`GODOT_VERSION` em `.github/workflows/`).
2. **Python 3.10 ou mais novo**, para as ferramentas de lint.
3. Na pasta do projeto:
   ```bash
   pip install -r requirements-dev.txt
   lefthook install
   ```
   Isso instala o `gdformat`, o `gdlint` e o `lefthook`, e ativa o hook de pre-commit. A partir daí, cada commit formata os `.gd` alterados e roda o lint neles. Se o `lefthook` não for encontrado no Windows, a pasta `Scripts` do Python não está no PATH; dá para rodar `python -m lefthook install`.

O hook é opcional, mas o CI roda as mesmas verificações. Sem ele, o erro só aparece no PR.

## Fluxo de trabalho

1. Pegue uma issue (ou crie uma) e se atribua.
2. Crie uma branch a partir da `main` atualizada, com um prefixo:

   | Prefixo | Para quê | Exemplo |
   | --- | --- | --- |
   | `feat/` | Funcionalidade nova, incluindo arte e áudio que entram no jogo | `feat/movimento-gato` |
   | `fix/` | Correção de bug | `fix/porta-andar-par` |
   | `docs/` | Documentação | `docs/diario-cerrado` |
   | `test/` | Só testes | `test/bfs-labirinto` |
   | `refactor/` | Mudança de código sem mudar comportamento | `refactor/mochila` |
   | `ci/` | Workflows, hooks, exportação | `ci/cache-godot` |
   | `chore/` | Manutenção geral | `chore/atualizar-gut` |

   Nomes em minúsculas, com hífen, sem acento. O nome nunca contém "claude", inclusive nas branches de agentes de IA.
3. Abra o PR para a `main` e preencha o template. Peça revisão de pelo menos uma pessoa do grupo.
4. O PR só entra com o check **CI OK** verde. Junte com **Squash and merge**, para cada PR virar um commit só na `main`.

## Estrutura de pastas

```
addons/            código de terceiros (GUT). Não edite.
autoload/          singletons registrados em Projeto > Configurações > Autoload
assets/
  art/
    characters/    Mingau, apotecária e pacientes
    creatures/
    regions/       uma subpasta por região, criada quando chegar o primeiro asset
    cabin/
    ingredients/   ícones, com o nome igual ao id do CSV (buriti.png)
    ui/
  audio/
    music/
    sfx/
  fonts/
data/              dados do jogo (CSVs, diário e falas em JSON)
scenes/
  cabin/           a cabana (cabin.tscn)
  player/          o Mingau
  region/          andares, labirinto, porta, ingrediente no chão
  creatures/
  ui/              menu inicial (main_menu.tscn, a cena inicial do jogo), HUD, diário, mochila, estoque, telas Fontes e Créditos
scripts/           lógica sem cena (BFS, gerador do labirinto, mochila, luz, save)
tests/             testes do GUT
tools/             scripts de linha de comando
```

- **O script de uma cena fica ao lado dela**, com o mesmo nome: `scenes/player/player.tscn` e `scenes/player/player.gd`. Uma cena que só serve a outra fica na mesma pasta.
- **`scripts/` é para regra que não depende de tela.** Se dá para testar sem instanciar uma cena, vai para lá. É o que permite cobrir BFS, mochila, luz e save com testes rápidos.
- **Autoload só para estado global de verdade**: dados carregados do CSV, estado da campanha e save. O arquivo fica em `autoload/` e o nome registrado é em PascalCase (`autoload/game_state.gd` vira `GameState`).
- **Assets ficam separados por tipo**, não por cena, porque vêm de pacotes de terceiros e cada um precisa ter a licença registrada.
- Pastas vazias levam um `.gitkeep`. Pode apagar quando a pasta ganhar o primeiro arquivo.

## Convenções de código

O código (pastas, arquivos, nós, classes, funções, variáveis, sinais) é em **inglês**. Comentários, documentação, mensagens de commit, PRs e todo texto que aparece no jogo são em **português**.

A exceção são os dados: as colunas e os ids do `data/ingredientes.csv` continuam como estão (`buriti`, `campos_rios`, `impar`). O código usa esses valores sem traduzir, e os ids de ingrediente, condição e região são sempre os mesmos do CSV.

| O quê | Padrão | Exemplo |
| --- | --- | --- |
| Pastas e arquivos | snake_case, sem acento | `scenes/region/floor_door.tscn` |
| Nós na cena | PascalCase | `Player`, `InteractionArea` |
| `class_name` e autoloads | PascalCase | `class_name Backpack`, `GameState` |
| Funções e variáveis | snake_case | `add_item()`, `current_light` |
| Funções e variáveis privadas | prefixo `_` | `_update_light()` |
| Constantes e valores de enum | UPPER_SNAKE_CASE | `const MAX_SLOTS := 6` |
| Sinais | snake_case, no passado | `item_collected`, `floor_cleared` |
| Testes | `test_` + nome do script testado | `tests/test_backpack.gd` |

Além disso:

- Siga o [guia de estilo do GDScript](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html). O `gdformat` e o `gdlint` já cobram a maior parte.
- Use tipagem estática: `var hearts: int = 7`, `func heal(amount: int) -> void`.
- Declare `class_name` só quando outro script precisar referenciar a classe.
- Um nó fala com os filhos chamando funções e com o pai emitindo sinais. Evite `get_parent()` e caminhos longos como `get_node("../../X")`.
- Números de balanceamento (luz, corações, espaços da mochila, golpes) ficam em constantes nomeadas ou `@export`, nunca soltos no código.

## Acessibilidade

- **Piso de fonte 16.** Nenhum texto que se lê fica abaixo de 16 px, no tema ou em `theme_override_font_sizes` das cenas. A opção "Texto grande" multiplica por 1,25 em cima disso.
- **Nada só por cor.** Todo aviso importante tem um segundo sinal além da cor (símbolo, texto, forma). O aviso de ataque das criaturas, por exemplo, mostra um "!" além do pulso vermelho.
- **Reduzir efeitos.** Qualquer efeito piscante, pulsante ou de tremor precisa respeitar `AudioSettings.reduce_effects` e ter uma versão estática (o marcador do aviso continua fixo).
- **Cores só pelo tema.** Cores de texto e tamanhos de fonte ficam em variações do `game_theme.tres` (`MutedLabel`, `HeadingLabel`, `ScrollButton`...), não em overrides soltos na cena ou no código. Texto precisa de contraste de pelo menos 4,5:1 com o fundo.

O `tests/test_accessibility.gd` confere o piso de fonte e o contraste das cores de texto do tema. Se trocar a arte de um fundo, atualize as cores médias no começo do teste.

## Testes

Os testes ficam em `tests/` e usam o [GUT](https://github.com/bitwes/Gut) (já incluído em `addons/gut`). Arquivos começam com `test_` e estendem `GutTest`.

- **No editor:** painel GUT na parte de baixo, botão Run All.
- **Na linha de comando:**
  ```bash
  godot --headless --import
  godot --headless -s res://tools/check_project.gd
  python3 tools/check_warnings.py
  godot --headless -s addons/gut/gut_cmdln.gd
  ```
  O `check_project.gd` abre todos os scripts e cenas e falha se algum tiver erro. O GUT só avisa quando um script de teste não compila e segue em frente, então essa verificação existe para pegar esse caso.

  Os **avisos do GDScript** (função estática chamada pela instância, divisão inteira, variável que sombreia uma da classe base, variável sem uso...) só aparecem no editor, na aba Depurador > Erros; o Godot headless não os mostra. O `tools/check_warnings.py` abre o editor sem janela, pergunta ao servidor de linguagem dele e falha se houver qualquer aviso. A CI roda esse passo, então o projeto deve ficar sempre com zero avisos. Precisa do `godot` no PATH e do projeto importado.

O que vale testar: tudo que é regra e não depende de tela. BFS, geração do labirinto, sorteio de pacientes e ingredientes, mochila, estoque, fórmula da luz e save.

## O CSV de ingredientes

`data/ingredientes.csv` é a fonte única dos ingredientes. Colunas:

| Coluna | Conteúdo |
| --- | --- |
| `id` | Identificador estável, em snake_case sem acento. Não mude depois que estiver em uso (o save guarda esse id). |
| `nome` | Nome que aparece no jogo |
| `regiao` | `amazonia`, `caatinga`, `campos_rios`, `cerrado`, `litoral` ou `mata_atlantica` |
| `paridade` | `impar` ou `par` |
| `condicoes` | Ids das condições separados por `\|`. O sufixo `:ou` marca alternativas: entre os ingredientes marcados assim na mesma condição, basta um (é o caso de camu-camu e acerola na anemia ferropriva). |

O jogo lê o CSV pelo autoload `IngredientData` (`autoload/ingredient_data.gd`), carregado uma vez na inicialização. Nenhum outro script deve abrir o arquivo. As consultas principais:

| Função | Devolve |
| --- | --- |
| `get_ingredient(id)` | O `Ingredient` com esse id, ou `null` |
| `get_ingredients_in(regiao, paridade)` | Ingredientes que aparecem nos andares dessa região e paridade |
| `get_ingredients_for(condicao)` | Todos os ingredientes que servem para a condição, alternativas incluídas |
| `get_requirements(condicao)` | Os requisitos da condição; cada um é um grupo de ids em que basta um |
| `is_condition_satisfied(condicao, ids)` | Se os ingredientes entregues cobrem a condição, aplicando a regra `:ou` |

O arquivo tem um `.import` com `importer="keep"`. Sem isso o Godot importaria o CSV como tabela de tradução. Não apague esse arquivo.

`tests/test_ingredients_csv.gd` confere o CSV contra o GDD: total de ingredientes, ids únicos, regiões e paridades válidas e quantidade de ingredientes por condição. Se o time mudar alguma dessas regras, atualize as constantes do teste junto.

## O arquivo de atendimentos

`data/atendimentos.json` guarda as falas de atendimento das 10 condições, tiradas do `Roteiro_Mingau.txt`, sem texto no código. Quem escreve ou revisa uma fala edita só esse arquivo e confere com o roteiro. Cada condição (id igual ao do CSV) tem quatro partes, cada uma uma lista de falas `{"speaker": ..., "text": ...}`, com `speaker` `patient`, `apothecary` ou `mingau`:

| Parte | Quando |
| --- | --- |
| `complaint` | O paciente descreve o que sente, na primeira conversa |
| `request` | A apotecária pede os ingredientes |
| `guidance` | A apotecária explica o papel de cada ingrediente e recomenda procurar atendimento de saúde, após a entrega completa |
| `thanks` | O paciente agradece |

`tests/test_treatments_data.gd` confere a estrutura: as 10 condições com as quatro partes e o falante certo em cada uma, o pedido citando os ingredientes exigidos e a recomendação de procurar atendimento de saúde. Ele não compara o texto com o roteiro; isso é conferência de quem revisa. As conversas gerais (introdução, entrega parcial, encerramento) ficam em `data/dialogos.json`, do sistema de diálogo.

## Diálogos e estados do jogo

`data/dialogos.json` guarda as conversas gerais do roteiro, por id em `conversations`: `intro`, `patient_reminder`, `delivery_partial` (o texto tem `{missing}`, trocado pelos ingredientes que faltam), `delivery_extras`, `delivery_empty`, `ending` (a última fala tem `choices`, com `go_home` e `keep_helping`), `ending_go_home` e `ending_keep_helping`. As falas têm o mesmo formato do `data/atendimentos.json`. O autoload `DialogueData` lê os dois arquivos e o `data/elenco.csv` (nome do paciente na caixa) uma vez; nenhum outro script abre esses arquivos. `tests/test_dialogue_data.gd` confere a estrutura.

A caixa de diálogo é `scenes/ui/dialogue_box.tscn`: nome de quem fala, texto aparecendo letra por letra, E ou clique para avançar, páginas para falas longas e botões para as escolhas. Em que ponto do roteiro o atendimento está (introdução, paciente atual, queixa, pedido, saída) fica em `GameState.attendance` (`scripts/attendance.gd`), e a cabana só mostra.

O jogo tem uma máquina de estados, `GameState.flow` (`scripts/game_flow.gd`): exploração, diálogo, entrega, menu e conclusão, com as transições permitidas em `GameFlow.TRANSITIONS`. Só a exploração deixa o gato andar, atacar e interagir; em qualquer outro estado o `GameState` pausa a árvore de cenas, e só a interface (`process_mode` Always) responde. **Nenhuma cena pausa o jogo direto**: um menu novo pede `GameState.flow.open_menu()` ao abrir e `close_menu()` ao fechar.

As opções do jogador ficam em `user://settings.cfg`, uma seção por autoload: `[display]` no `DisplaySettings`, `[audio]` e `[accessibility]` no `AudioSettings` (volumes dos barramentos `Music` e `SFX`, mudo, `reduce_effects` e `large_text`) e `[input]` no `InputSettings` (teclas trocáveis, com duas por ação, e o botão do controle das ações de botão, chaves `pad_<ação>`). O `TextSize` aplica o "Texto grande" ao tema e aos `theme_override_font_sizes` dos nós; **ação nova que o jogador possa trocar entra em `InputSettings.REMAPPABLE`** (e em `PAD_REMAPPABLE` se tiver botão de controle) (e o `InputSettings` é o único script que pode ler eventos de tecla, exceção registrada em `tests/test_input_map.gd`). Sem janela (modo headless) as teclas salvas não mexem no Input Map.

O jogo é todo jogável no controle (testado com o desenho do Xbox; o PlayStation só muda os nomes nas dicas). O padrão fica no Input Map do `project.godot`: andar no analógico esquerdo e no direcional (o `Input.get_vector` já respeita a intensidade do analógico), A interage (e confirma nos menus), X arranha, Y abre o diário, RB abre a mochila, Start pausa e B volta. Ação nova precisa de botão de controle no `project.godot`, e botão fixo (B, Start, direcional) não pode ser dado a outra ação. Menu novo precisa de um botão em foco ao abrir (`grab_focus()`), senão o controle e o teclado não conseguem navegar. As dicas na tela não escrevem a tecla no texto: peça `InputSettings.prompt_text(&"interact")`, que devolve a tecla ou o botão do último aparelho usado, e escute `InputSettings.device_changed` e `bindings_changed` para atualizar. Cada autoload grava só as suas seções e preserva as outras. **Todo efeito que pisca ou treme respeita `AudioSettings.reduce_effects`** (ver a piscada em `player.gd` e o aviso em `creature.gd`); o tremor de câmera, quando existir, também. Efeitos sonoros novos tocam no barramento `SFX`: cadastre o id em `scripts/sfx_catalog.gd` (variações e ganho em dB) e toque com `Sfx.play(SfxCatalog.ID)`. Os arquivos (`<id>_<n>.ogg`, do Kenney, CC0) ficam no ApotegatoAssets em `audio/sfx/` (gerados por `tools/gerar_sfx.sh` de lá) e o `fetch_assets.sh` os instala em `assets/audio/third_party/sfx/`; sem eles o jogo fica em silêncio. Todo `BaseButton` já toca o clique de menu sozinho. A tela de opções é `scenes/ui/options_menu.tscn` e o menu de pausa, `scenes/ui/pause_menu.tscn` (uma instância em cada cena de jogo, abre com a ação `pause`).

## Abertura do jogo

Um jogo novo começa pela cutscene `scenes/ui/intro_cutscene.tscn` (9 s): o Mingau anda diante da Unifor, um portal se abre, aparece um "!" e ele salta no portal, com lampejo e fade para a cabana. **Carregar jogo não passa por ela.** A cena é montada com a arte do jogo, sem arquivo de vídeo: o fundo (320 x 180, ampliado 3 vezes), o portal e o balão ficam em `assets/art/intro/` (arte própria do grupo, credita em `data/creditos.csv`), a música é a do vídeo original, em `assets/audio/intro/intro_music.ogg`, tocada no barramento `Music` (ela substitui a do menu e para ao pular), o Mingau vem da `MingauSprites` (sem a folha, usa o gato provisório) e o brilho e a sombra são feitos em código. O roteiro (tempos, posições, fades) é lógica pura em `scripts/intro_timeline.gd`, coberta por `tests/test_intro_timeline.gd`; para mudar um momento, mexa nas constantes de lá. Pula-se com interagir, confirmar, cancelar, pausar ou um clique (`tests/test_intro_cutscene.gd`), e com `AudioSettings.reduce_effects` o lampejo fica suave e o portal para de pulsar. Para ver a cena sem passar pelo menu, abra `intro_cutscene.tscn` no editor e rode a cena atual (F6).

## Tamanho da campanha

A campanha tem 10 atendimentos por padrão. Para testar com menos (por exemplo, para chegar rápido ao final), crie a configuração `apotegato/campanha/atendimentos` em **Projeto > Configurações do Projeto** (com "Configurações avançadas" ligado) e dê um número de 1 a 10. Não suba essa mudança no `project.godot`. O contador "Atendimentos N/10" aparece no painel de região da exploração; depois de "Continuar ajudando", ele vira "Modo contínuo". Escolher "Voltar para a Unifor" abre a tela de fim (`scenes/ui/ending_screen.tscn`).

## O arquivo de fontes

`data/fontes.json` guarda as referências científicas que aparecem na tela **Fontes** do menu inicial, uma entrada por condição (na mesma ordem do `data/diario.json`). Cada ingrediente da condição tem `id` (igual ao do CSV), `summary`, `limitations` e `references`, uma lista de `{"text": ..., "url": ...}`. Listas dentro dos textos usam uma linha por item, começando com `• `. O arquivo é lido por `scripts/sources_data.gd`; o nome do ingrediente na tela vem do CSV.

`tests/test_sources_data.gd` confere que todo par condição–ingrediente do `data/ingredientes.csv` tem resumo e pelo menos uma referência com link. Ingrediente novo no CSV precisa das suas fontes aqui.

## Versões e entregas

Cada sprint termina com uma tag de versão. Quando a `main` estiver pronta para a entrega:

```bash
git checkout main && git pull
git tag v0.1.0        # sprint 1 = v0.1.0, sprint 2 = v0.2.0, ...
git push origin v0.1.0
```

O workflow **Release** roda os testes, exporta o `.exe` para Windows e cria a release no GitHub com o `.zip` anexado e as notas geradas a partir dos PRs. Esse é o link que vai para o professor.

Para gerar um build sem criar release (para testar no Windows, por exemplo), vá em **Actions → Release → Run workflow**. O `.zip` fica disponível como artifact da execução por 14 dias.

## Assets de terceiros

Prefira licença CC0 ou CC BY. Para cada asset, registre nome, autor, origem, finalidade e licença em `data/creditos.csv` (colunas `nome`, `autor`, `origem`, `finalidade`, `licenca` e `tipo`, que é `arte` ou `audio`). O `tests/test_credits_csv.gd` confere que nenhum campo ficou vazio. Os créditos aparecem na tela Créditos.

### Onde fica a arte de terceiros

Vários pacotes de arte proíbem redistribuir os arquivos originais, e este repositório é público. Por isso a arte de terceiros **não vai no git**: ela fica no repositório privado [`ApotegatoAssets`](https://github.com/gsaraiva2109/ApotegatoAssets) e é baixada para `assets/art/third_party/`, pasta que o `.gitignore` ignora. A arte provisória feita por nós continua em `assets/art/` e o projeto abre sem erro mesmo sem a de terceiros.

Os derivados de arte de terceiros (como os bichos das criaturas, no estilo da capivara do Rainloaf) também ficam só no repositório privado. Packs CC0 ou CC BY sem cláusula de redistribuição podem ir no repositório público, com crédito na tela Créditos.

### Atalho: `tools/setup.sh`

`bash tools/setup.sh` faz tudo de uma vez: instala o `requirements-dev.txt` (inclui o Pillow, usado no recorte da interface), ativa o `lefthook` e baixa a arte. Você não precisa de token: o `ASSETS_READ_TOKEN` é só da CI, e localmente vale o seu acesso de colaborador ao `ApotegatoAssets`. Sem acesso, o script avisa e o jogo roda com a arte provisória. Depois de um `git pull` que mude algo, o hook `post-merge` do `lefthook` roda o `fetch_assets.sh` de novo.

### Baixando a arte localmente

1. Peça acesso de leitura ao `ApotegatoAssets` para o Gabriel.
2. Garanta que o git tem credenciais do GitHub (`gh auth login` ou o gerenciador de credenciais; ou use `--ssh` com sua chave).
3. Na raiz do projeto:
   ```bash
   bash tools/fetch_assets.sh        # HTTPS
   bash tools/fetch_assets.sh --ssh  # SSH
   ```
4. Abra o projeto no Godot, que importa os arquivos novos. Repita o comando quando a arte mudar no repositório privado.

Como a arte provisória (cabana, regiões, interface e Mingau) e a de terceiros ficam no `.gitignore`, **trocar de branch com `git checkout` nunca conflita com elas**. O `fetch_assets.sh` primeiro gera a arte provisória (`tools/gerar_provisorios.sh`, precisa de Python 3 com Pillow) e depois aplica a do pacote. Ele só baixa o `ApotegatoAssets` quando o repositório mudou desde a última vez (guarda o commit em `assets/art/third_party/.commit`); sem rede, reaproveita a cópia local. Use `--forcar` para baixar de novo. O `lefthook` roda o script depois de cada `pull`/`merge` e de cada troca de branch. A arte provisória nova entra pelos scripts `tools/make_*_art.py` (o Mingau provisório fica em `tools/provisorio/`), nunca como PNG commitado.

No Windows, rode pelo Git Bash.

### Como adicionar ou trocar arte de terceiros

1. Faça o commit dos PNGs e dos `.import` no `ApotegatoAssets`, mantendo as pastas que o jogo espera dentro de `assets/art/third_party/`.
2. Registre nome, autor, origem e licença em `data/` (créditos) no PR do jogo que passa a usar a arte.
3. Nunca force o `git add` de algo dentro de `assets/art/third_party/` no repositório público.

### Arte substituta da cabana

O `ApotegatoAssets` tem uma pasta `overrides/art/` com recortes do Epic RPG World - House Interiors, com os mesmos nomes da arte provisória de `assets/art/cabin/`. O `tools/fetch_assets.sh` copia esses arquivos por cima da provisória, e a cabana (22 x 13 tiles, `cabin.tscn`) passa a usar a arte definitiva. Cada móvel é um nó de `World` (corpo estático com `Sprite2D` ancorado pelo centro da base e colisão na base), que dá para arrastar no editor do Godot com o ímã de 32 px ligado; os enfeites (janelas, tapetes) são `Sprite2D` soltos. Como a arte de terceiros não pode ir para o git público, esses PNGs não são versionados (estão no `.gitignore`): `tools/gerar_provisorios.sh` gera a arte provisória na sua máquina e o `fetch_assets.sh` aplica a do pacote por cima.

O mesmo mecanismo vale para os tilesets das regiões (`overrides/art/regions/<id>/tileset.png`, 128 x 32, montados com Forest Tilesets, RPG Beach Tileset e Pixel Trees 32x32) e para o Mingau: `overrides/art/characters/mingau_sheet.png` (352 x 320, células de 44 x 40, uma linha por direção na ordem sul, sudeste, leste, nordeste, norte, noroeste, oeste, sudoeste, e oito colunas: parado, 4 de andar, aviso, golpe e volta do arranhão; já vem para a direita, sem espelhar). A folha é derivada do gato da MasuOne (gerador em `derivados/mingau/` do ApotegatoAssets). Sem ela, o gato usa `mingau_placeholder.png`, o quadro original do pacote. As criaturas seguem o mesmo mecanismo: `overrides/art/creatures/<sprite>/andar.png` (5 células de 44 x 32) e `golpe.png` (3 células: aviso, golpe e volta), todas viradas para a esquerda, onde `<sprite>` é a coluna `sprite` do `data/criaturas.csv` (`toucan`, `jaguar`, `capybara`...). O jogo monta o caminho em tempo de execução e só carrega se o arquivo existir, então sem a arte a criatura usa o sprite provisório, sem aviso no console. O tile de saída de cada região continua o provisório, na cor da Tabela 3. Quem rodar o jogo sem acesso ao repositório privado vê a arte provisória.

O `Room` desenha o tile de chão (tile 0) por baixo de todas as células, para a grama ser igual em todo o andar. Por isso, **nos tilesets de região (de terceiros ou provisórios), a barreira (tile 2) e a saída (tile 3) precisam ter fundo transparente**; só o chão e a parede da borda ficam opacos (a água de Campos e Rios e do Litoral e o açude da Caatinga também, porque são trocados pelo `water.png`, de 8 quadros). Se uma peça nova trouxer o chão pintado atrás, o quadrado aparece com uma grama diferente: recorte o fundo com `tools/cut_tile_background.py` (use `--tile 3` para a saída) e confira com `--preview`. No `ApotegatoAssets`, o `tools/gerar_regioes.py` recusa um `exit.png` opaco.

### Interface (UI Medieval Mega)

O pacote da ToffeeCraft é uma spritesheet única (`toffeecraft-ui-medieval-mega/MedievalUiMega/medieval.png` no `ApotegatoAssets`) e a licença proíbe redistribuir. O `tools/fetch_assets.sh` roda o `tools/crop_ui_pack.py` no fim, que recorta as peças do tema (painel, botões, tábua de madeira das placas, barra, mochila, cursor do mouse e corações do HUD) por coordenadas e as grava em `assets/art/ui/`, por cima da arte provisória de mesmo nome e tamanho (gerada por `tools/make_ui_art.py` e `tools/make_heart_art.py`). Esses arquivos também estão no `.gitignore`, então o recorte nunca entra em commit. Os interruptores e os ícones da tela de opções (fechar, engrenagem, som, mudo, casa e play) **não têm arte provisória**: só existem depois de o `crop_ui_pack.py` rodar com o pacote baixado (a tela de opções e o menu de pausa não abrem sem eles). Para trocar uma peça, edite o dicionário `CROPS` do script (ou `ICON_GLYPHS` e as caixas do interruptor, nas peças sem provisória). O tema `scenes/ui/game_theme.tres` usa 9-slice com margens que valem para a arte provisória e para a definitiva.

### Músicas

A trilha tem oito faixas em loop: `menu`, `cabana` e uma por região (`amazonia`, `caatinga`, `campos_rios`, `cerrado`, `litoral`, `mata_atlantica`). O autoload `Music` (`autoload/music.gd`) troca de faixa com fade, sem reiniciar se a faixa pedida já está tocando. As cenas pedem a música em `_ready` (`Music.play(MusicCatalog.CABIN)`, `Music.play_region(...)`).

Os arquivos ficam no `ApotegatoAssets`, em `audio/music/<id>.ogg` (por exemplo `audio/music/cerrado.ogg`), e o `tools/fetch_assets.sh` os copia para `assets/audio/third_party/music/`, pasta ignorada pelo git. Sem o arquivo, a faixa fica em silêncio e o jogo roda normalmente. Ao incluir uma faixa, registre nome, autor, origem e licença em `data/creditos.csv` (tipo `audio`) no mesmo PR.

### Na CI

Os workflows **CI** e **Release** rodam `tools/fetch_assets.sh` antes de importar o projeto, usando o secret `ASSETS_READ_TOKEN`. Na CI de PR o passo é pulado se o secret não existir (PRs de forks); na Release ele é obrigatório.

**Para quem administra o repositório: criar o token**

1. GitHub → Settings → Developer settings → Personal access tokens → **Fine-grained tokens** → Generate new token.
2. Resource owner: `gsaraiva2109`. Repository access: **Only select repositories** → `ApotegatoAssets`.
3. Permissions → Repository permissions → **Contents: Read-only** (o Metadata read-only vem junto). Nada mais.
4. Defina uma validade e anote a data para renovar.
5. No repositório público: Settings → Secrets and variables → Actions → **New repository secret**, nome `ASSETS_READ_TOKEN`, valor o token gerado.
