# 5 · Gravació i vídeo amb subtítols

## Gravar la pantalla de la màquina

VirtualBox grava la pantalla del convidat en un `.webm`, sense dependre de l'escriptori de l'amfitrió
(a GNOME 50 només hi ha Wayland i les eines antigues de captura X11 ja no funcionen).

```bash
VBoxManage modifyvm prova --recording=on --recording-screens=0 \
  --recording-file="$HOME/demo/gravacio.webm" --recording-video-res=1280x800 \
  --recording-video-fps=25 --recording-opts=vc_enabled=true,ac_enabled=false
```

La gravació comença quan engegues la màquina i s'acaba quan s'atura. El fitxer surt com a
`gravacio-screen0.webm`. Els avisos de la finestra de VirtualBox (com «Mouse integration») **no** surten.

!!! warning "Cal la finestra oberta"
    Amb VirtualBox 7.2.22 i el controlador VMSVGA, si la màquina s'engega amb `--type headless` la gravació
    surt **tota negra** (en una prova de 2 minuts: 12 kB sense finestra, 9 MB amb finestra). Grava sempre
    amb `--type gui`; `demo-vbox.sh` rebutja `--headless` quan grava.

## Subtítols sincronitzats

El guió apunta en un fitxer quan comença cada pas (`segons<TAB>velocitat<TAB>text`). Amb això,
[`munta_video.py`](https://github.com/diegogonzalez48/VirtualBox-Segur/blob/main/exemples/demo-gravada/eines/munta_video.py):

1. Talla la gravació en trams, un per pas (`trim`).
2. Accelera cada tram segons la seva velocitat (`setpts`), però cap subtítol dura menys de 4 s ni més de 20 s.
3. Hi afegeix una pantalla inicial amb les ordres executades a l'amfitrió.
4. Ho uneix (`concat`) i afegeix una franja negra a sota (`pad`), perquè els subtítols no tapin el terminal.
5. Hi crema els subtítols (`subtitles`, amb libass) i ho codifica en H.264.

!!! tip "Una trampa de Bash: `grep -q` amb `pipefail`"
    `ffmpeg -filters | grep -q subtitles` pot fallar encara que el filtre hi sigui: `grep -q` acaba abans
    d'hora, `ffmpeg` rep SIGPIPE i, amb `set -o pipefail`, tota la canonada «falla». Fes servir
    `grep … >/dev/null`.

!!! tip "Una trampa de `timeout`"
    `timeout 8 htop` es queda penjat en un terminal: `timeout` posa el programa en segon pla i el sistema
    l'atura quan vol dibuixar. Per a programes interactius: `timeout --foreground -s INT 8 htop`.
