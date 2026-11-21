# Roadmap

## Fet (2.0)

- [x] Enrutament per projecte (resposta, `#prefix`, general)
- [x] Cursor independent per projecte
- [x] Dimoni amb arrencada automàtica (launchd / systemd)
- [x] Hooks de Claude Code amb injecció a la sessió
- [x] Suport de sandbox (estat alternatiu + lectura de l'inbox compartit)
- [x] Bateria de 19 proves contra un mock, sense xarxa ni token
- [x] Enduriment de seguretat (token ocult, permisos 600/700, un sol poller)

## Pendent

- [ ] **`tgb sync`** — traspassar l'estat entre màquines via un repo privat
      (`112books/tgb-estat`). Disseny: un clon local a `~/.local/share/tgb/estat`, una carpeta
      per projecte, `tgb sync` = copiar `.tgb/` + commit + push, `tgb sync pull` al revés.
- [ ] Rotació de `inbox.jsonl` (avui creix sense límit).
- [ ] Gestió de `429 Too Many Requests` amb espera exponencial.
- [ ] Proves automàtiques a GitHub Actions (`./test/run-tests.sh` ja és autònom).
- [ ] Llicència explícita (ara no n'hi ha cap fitxer).
- [ ] Adaptació a Windows (`msvcrt.locking` en lloc de `fcntl`).
- [ ] `tgb send --voice` i suport de notes de veu entrants (transcripció).
