# Keymap cheat sheet (custom keys only)

`<leader>` = Space. Press it and wait: which-key lists everything, including LazyVim's own keys.
Checked for collisions against LazyVim, its active extras (blink, fzf, neo-tree, dotnet, python) and the installed plugins.

## AI — `<leader>a`
| Key | Action |
|---|---|
| `<leader>aT` | completion on/off |
| `<leader>aP` | switch completion provider (Copilot ⇄ Minuet) |
| `<leader>ac` / `af` | Claude Code toggle / focus |
| `<leader>ar` / `aC` / `am` | Claude: resume / continue / pick model |
| `<leader>ab` | Claude: add this buffer to context |
| `<leader>as` (visual) | Claude: send selection |
| `<leader>aa` / `ad` | Claude: accept / deny proposed diff |
| `<leader>ao` | opencode toggle |
| `<leader>ax` / `aX` | opencode: ask about this / actions |

Insert mode (acts on the active provider): `<M-l>` accept, `<M-w>` word, `<M-L>` line, `<M-]>` / `<M-[>` next / prev, `<C-]>` dismiss.
Setup: `:Copilot auth`; Minuet needs `CODESTRAL_API_KEY`.

## Debug — `<leader>d`
`db` breakpoint · `dB` conditional · `dc` continue/start · `di` step in · `do` step over · `dO` step out · `dl` run last · `dr` REPL · `dt` terminate · `du` debug UI.
(.NET: "Build & launch project"; JS: pwa-node; Godot: needs the editor's Debug Adapter on.)

## Git — `<leader>g`
LazyVim: `gg` lazygit · `gh*` hunks (`ghs` stage, `ghp` preview, `ghb` blame) · `gl` log · `gf` file history · `gb` blame line · `gB` browse.
Added: `gv` Diffview (working tree / merge conflicts) · `gF` Diffview file history · `gq` close Diffview.
In a conflict: `]x` / `[x` next conflict, `<leader>co` ours, `<leader>ct` theirs, `<leader>cb` base.

## Database
`<leader>D` database UI (`A` adds a connection). In `.sql` buffers: `<leader>S` run buffer (visual: selection), `<leader>W` save query, `<leader>E` edit bind params.
Note: in `.sql` buffers these shadow LazyVim's `<leader>S` (scratch) and `<leader>E` (explorer cwd; use `<leader>fE`).

## Navigation
Harpoon: `<leader>H` pin file · `<leader>h` menu · `<leader>1`–`5` jump. Flash: `s` jump, `S` treesitter jump.

## Markdown (markdown buffers only)
`<leader>cp` browser preview · `<leader>um` toggle rendering.

## Known quirks
- `<C-]>` in insert mode replaces Vim's "trigger abbreviation" key.
- `<M-[>` / `<M-]>` need a terminal that sends proper Alt sequences (Alacritty does).
- Godot external-editor and .NET/Roslyn setup: see `/etc/nixos/AGENTS.md`.
