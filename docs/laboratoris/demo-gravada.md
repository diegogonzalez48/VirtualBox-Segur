# Lab · Demo gravada (server i desktop)

**Objectiu:** obtenir un vídeo amb subtítols on es veu com es crea una màquina, s'hi instal·la Ubuntu 26.04
sense tocar res i s'hi executen ordres, tot des d'un sol guió:
[`exemples/demo-gravada/demo-vbox.sh`](https://github.com/diegogonzalez48/VirtualBox-Segur/tree/main/exemples/demo-gravada).

| Edició | Què es veu | Temps | Disc |
| --- | --- | --- | --- |
| `server` | Consola (tty1) amb les ordres que s'escriuen soles | 30-45 min | 35 GB |
| `desktop` | Escriptori GNOME amb un terminal Ptyxis maximitzat | 45-75 min | 55 GB |

## 0. Requisits

```bash
sudo apt install ffmpeg fonts-dejavu-core python3 curl     # VirtualBox 7.2: capítol 1
git clone https://github.com/diegogonzalez48/VirtualBox-Segur.git
cd VirtualBox-Segur/exemples/demo-gravada
./demo-vbox.sh --comprova --edicio desktop                 # ha de sortir tot amb ✔
```

## 1. Gravar

```bash
./demo-vbox.sh --edicio server        # o --edicio desktop
```

Mentre treballa, **no toquis la finestra de la màquina** (el que hi escriguis surt al vídeo). En acabar:
`~/demo-vbox/sortida-<màquina>/demo.mp4` i `subtitols.srt`.

## 2. Zero errors a la primera: l'assaig

Si ja tens una màquina instal·lada (d'una gravació anterior), prova-hi les ordres **abans** de gravar:

```bash
./demo-vbox.sh --assaig --edicio desktop                    # o amb --nom i --clau d'una altra màquina
```

Executa totes les ordres al terminal de la màquina, sense muntar vídeo, i diu quines fallen. Quan surt
«Assaig correcte», esborra la màquina i grava:

```bash
./demo-vbox.sh --esborra --edicio desktop && ./demo-vbox.sh --edicio desktop
```

## 3. Si alguna cosa s'atura

| Ordre | Quan |
| --- | --- |
| `--continua` | La gravació s'ha aturat a mitges però la màquina segueix encesa |
| `--munta` | Només vols tornar a muntar el vídeo (canvi de subtítols o de velocitats) |
| `--esborra` | Començar de zero (les ISO es queden a `~/demo-vbox/iso`) |

## 4. Canviar les ordres de la demo

Cada edició té la seva llista. Format: `velocitat|explicació|ordre` (sense cometes simples a l'ordre):

```text
--8<-- "exemples/demo-gravada/ordres-desktop.txt"
```

## 5. Com funciona per dins

```text
 amfitrió                                             màquina (convidat)
 ─────────                                            ──────────────────
 demo-vbox.sh ── guestcontrol copyto ─────────────►  /tmp/demo/ (ordres.txt, executa.sh…)
              ── guestcontrol run prepara-*.sh ──►  sudo temporal + terminal visible
              ── "echo 3 > /tmp/demo/cua" ───────►  executa.sh tecleja i executa la línia 3
              ◄─ "test -f /tmp/demo/fet.3" ───────  codi de sortida de l'ordre
 passos.tsv (hora de cada pas) ─► munta_video.py ─► demo.mp4 amb subtítols
```

- L'amfitrió **no envia ordres arbitràries**: només el número de línia d'un fitxer que és al repositori.
- El terminal de la demo s'obre com a servei de l'usuari: `systemd-run --user` a l'escriptori
  (Ptyxis) i `systemd-run -p TTYPath=/dev/tty1` al servidor.

## Preguntes per a l'alumnat

1. Per què el guió passa la contrasenya amb `--passwordfile` i no amb `--password`?
2. Què passaria si no s'esborrés `/etc/sudoers.d/90-demo` en acabar?
3. Per què la cua és un FIFO (`mkfifo`) i no un fitxer normal?
4. Quines dades surten de la màquina si deixes la telemetria per defecte? Com ho comproves?
