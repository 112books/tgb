# Integració amb projectes

`tgb` no necessita res especial per projecte: funciona des de qualsevol directori. Però amb
diversos projectes oberts alhora, convé marcar-los.

## `tgb init`

```bash
cd ~/projectes/el-meu-projecte
tgb init
```

Fa dues coses:

1. Crea `.tgb/config.json` amb el nom del projecte. Aquest nom és el que surt als avisos i el
   que fa servir l'enrutament (`#nom`). És estable encara que canviïs el nom de la carpeta.
2. Posa `.tgb/` al `.gitignore`.

## Enrutament

| Tu escrius | Arriba a |
|---|---|
| Resposta a un avís | el projecte que el va enviar |
| `#sbb revisa els preus` | `sbb` (i el prefix no arriba a l'agent) |
| Qualsevol altra cosa | general: cada projecte la veu una vegada |

## Repos públics

`.tgb/` és estat local: **mai** no s'ha de versionar. `tgb init` ho posa al `.gitignore`, però
val la pena comprovar-ho:

```bash
git check-ignore -v .tgb/config.json
```

Si necessites compartir l'estat entre màquines, fes-ho en un repo **privat** (per exemple
`112books/tgb-estat`), mai dins del repo públic del projecte. Vegeu `docs/ROADMAP.md`.
