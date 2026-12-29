# A WM perfeita

Lista viva do que eu gostei em cada WM/DE que testei, para um dia juntar tudo
num setup só. Cada item diz **de onde veio** e **onde está implementado**, para
dar para portar depois.

---

## Layout e janelas

### Abas e grupos de abas aninhados
- **De onde:** SwayFX (dotfiles da elenapan), 2026-12
- **O que é:** janelas podem ficar em abas, e um grupo de abas pode ficar lado a
  lado com outras janelas ou outros grupos (ex.: kitty à esquerda, Firefox +
  Telegram em abas à direita). Cada aba tem um ícone colorido por app na barra
  de título.
- **Como funciona:** árvore de containers do sway (layouts `tabbed`, `stacking`,
  `splith`, `splitv`); workspaces começam em abas (`workspace_layout tabbed`).
  Atalhos: `Super+w` (abas ↔ split), `Super+s` (split inteligente),
  `Super+Shift+Enter` (direção do split).
- **Onde:** `home/desktop/swayfx/sway/rules` (workspace_layout),
  `sway/appearance` (ícones/cores das abas via `title_format`), `sway/keys`.
- **Pra levar adiante:** qualquer WM i3-like (sway, i3) tem isso nativo. No
  Hyprland existe `group` (abas), no Niri existem colunas em abas
  (`toggle-column-tabbed-display`).

### Workspaces por monitor (obrigatório)
- **De onde:** pedido meu depois de testar o SwayFX, 2026-12. O sway vem com
  workspaces globais: `Super+6` no monitor 1 mudava o que estava no monitor 2.
  **Nunca mais quero isso.**
- **O que é:** cada monitor tem os próprios workspaces 1–10. `Super+N` vai para
  o workspace N *do monitor focado*, e `Super+Shift+N` / `Super+Ctrl+N` mandam a
  janela para o N desse mesmo monitor. Um monitor nunca mexe no outro. Para
  mudar de monitor: `Super+Shift+←/→` (foco) e `Super+Ctrl+Shift+←/→` (janela).
  Cada monitor mostra a sua faixa de indicadores no topo.
- **Como funciona no swayfx:** por baixo, DP-1 usa os workspaces 1–10 e DP-2 os
  11–20. O script `sway/scripts/ws` descobre o monitor focado (ordem da esquerda
  pra direita) e soma 10 por monitor. O workspace de jogos é o 2 (DP-1).
- **Onde:** `home/desktop/swayfx/sway/scripts/ws`, `sway/keys` (Super+N),
  `sway/output` (qual workspace fica em qual monitor),
  `eww/windows/workspaces.yuck` (uma faixa por monitor) e `eww/scripts/init`.
- **Pra levar adiante:** mango/dwm/awesome já funcionam assim (tags por monitor).
  No Hyprland precisa de plugin (`split-monitor-workspaces`); no Niri os
  workspaces já são por monitor.

## Visual

### Tema de cores "aphelion"
- **De onde:** SwayFX (dotfiles da elenapan), 2026-12
- **O que é:** fundo azul-marinho bem escuro, texto creme, destaques em
  vermelho, ciano, laranja, azul e roxo.
- **Paleta:**

  | nome | cor | | nome | cor |
  |---|---|---|---|---|
  | fundo (`xbg`) | `#101319` | | texto (`xfg`) | `#f4f3ee` |
  | `x0` (superfície) | `#171b24` | | `x8` (apagado) | `#3A435A` |
  | `x1` vermelho | `#E34F4F` | | `x9` | `#DE2B2B` |
  | `x2` ciano | `#69bfce` | | `x10` | `#56B7C8` |
  | `x3` laranja | `#e37e4f` | | `x11` | `#DE642B` |
  | `x4` azul | `#5679E3` | | `x12` | `#3E66E0` |
  | `x5` roxo | `#956dca` | | `x13` | `#885AC4` |
  | `x6` azul claro | `#5599E2` | | `x14` | `#3F8CDE` |
  | `x7` | `#f4f3ee` | | `x15` | `#DDDBCF` |

- **Onde:** `home/desktop/swayfx/sway/colors`, `eww/colors.scss`,
  `kitty/colors.conf`, `rofi/colors.rasi`. Original:
  `config/colorschemes/aphelion` no repo dela.

## Detalhes e personalidade

### Coelho ASCII que reage ao mouse no powermenu
- **De onde:** SwayFX (dotfiles da elenapan), 2026-12
- **O que é:** no powermenu (`Super+x`) tem um coelhinho em ASCII; ao passar o
  mouse em cima ele fecha os olhos, como se ganhasse carinho:
  ```
  (\ /)        (\ /)
  ( . .)  →    ( ^ ^)
  c(")(")      c(")(")
  ```
- **Como funciona:** um `eventbox` do eww com `:onhover`/`:onhoverlost` troca a
  variável `bunny-head`; as patas usam a cor `x1` (vermelho).
- **Onde:** `home/desktop/swayfx/eww/windows/powermenu.yuck` (~linha 100 e as
  `defvar` no fim do arquivo), estilo em `eww/windows/powermenu.scss` (`.terminal`, `.bunny`).

---

## Ideias / quero testar
<!-- coisas que ainda não vi funcionando mas quero ter -->

## Não gostei
<!-- para não repetir -->

### Tela cheia "engole" as outras janelas do workspace
- **De onde:** SwayFX (dotfiles da elenapan), 2026-12
- **O que aconteceu:** um jogo abriu em tela cheia no mesmo workspace em que
  estava o Discord. O Discord ficou escondido atrás e não dava para chegar nele
  sem fechar o jogo; trocar de workspace (`Super+número`) não ajudava, porque o
  Discord estava *no mesmo* workspace do jogo.
- **Por que:** no sway a tela cheia cobre o workspace inteiro, e as outras
  janelas dele só voltam quando a tela cheia sai (`Super+f`). Além disso,
  `sway/rules` força tela cheia em todo jogo da Steam (`steam_app_*`), e o jogo
  abre no workspace que estiver focado.
- **Contornado no swayfx:** `sway/rules` agora manda `steam_app_*` e gamescope
  para o workspace 2 (DP-1, principal), que virou o workspace só de jogos
  (o mesmo da lista `assign` dela), e leva o foco junto (`$ws_games`).
- **O que eu quero na WM perfeita:**
  - jogos abrindo num workspace/monitor próprio, sem invadir o que já está aberto;
  - um jeito óbvio de chegar em qualquer janela mesmo com algo em tela cheia
    (alt-tab global, overview estilo `Super+Tab` do mango/DMS, ou lista de janelas).
