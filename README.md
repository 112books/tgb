# tgb — pont Telegram per a agents

Treballa amb la IA i controla-la des del mòbil. Quan l'agent acaba, quan s'encalla o quan
tens un dubte, reps un missatge; tu respons o dones ordres, i l'agent continua.

Un sol fitxer de Python, **sense dependències ni serveis de tercers**: les crides van directes
a l'API de Telegram des de la teva màquina.

```
 Telegram  ←→  dimoni (polling)  ←→  inbox per projecte  ←→  agent (tgb check / tgb ask)
```

## Instal·lació

```bash
./install.sh                 # CLI a ~/tools/tgb, enllaç a ~/.local/bin, skill global, dimoni
tgb setup                    # token de @BotFather + detecció automàtica del xat
tgb doctor
```

Cada projecte on vulguis fer-lo servir:

```bash
cd ~/projectes/el-meu-projecte
tgb init                     # crea .tgb/ i el posa al .gitignore
```

## Ordres

| Ordre | Què fa |
|---|---|
| `tgb send "text"` | avís |
| `tgb send - ` | el text ve d'stdin (salts de línia segurs) |
| `tgb ask "pregunta?" -o "sí|no"` | botons + espera la resposta; la imprimeix |
| `tgb check` | ordres noves d'aquest projecte. **Exit 3** si no n'hi ha |
| `tgb status "…"` / `tgb done "…"` | estat que acompanya els avisos / tancament |
| `tgb init` | marca el projecte actual |
| `tgb daemon install` | recepció permanent (launchd / systemd) |
| `tgb hooks install` | integració amb Claude Code |
| `tgb doctor` | diagnòstic |

Codis de sortida: `0` fet · `1` error · `2` sense resposta · `3` cap ordre nova.

## Enrutament amb molts projectes

| Tu escrius | Arriba a |
|---|---|
| Resposta a un avís (o un botó) | el projecte que va enviar aquell avís |
| `#sbb revisa els preus` | el projecte `sbb` |
| Qualsevol altra cosa | **general** (cada projecte la veu una vegada) |

Cada projecte té el seu cursor: no es barregen.

## Documentació

- [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md) — com funciona per dins
- [`docs/SEGURETAT.md`](docs/SEGURETAT.md) — model de seguretat i auditories
- [`docs/PROJECTES.md`](docs/PROJECTES.md) — com s'integra a cada repo
- [`docs/FEINA.md`](docs/FEINA.md) — portar-ho a una altra màquina
- [`docs/ROADMAP.md`](docs/ROADMAP.md) — què falta

## Proves

```bash
./test/run-tests.sh
```

19 comprovacions contra un mock de la Bot API: enrutament, cursors, `ask`, hooks, permisos
de fitxers i que el token no surti mai per pantalla. No toca la xarxa ni el bot real.

## Llicència

MIT. Vegeu [LICENSE](LICENSE).
