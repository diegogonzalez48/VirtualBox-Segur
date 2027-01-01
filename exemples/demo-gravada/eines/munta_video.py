#!/usr/bin/env python3
"""munta_video.py — Munta el vídeo final de la demo a partir de la gravació de VirtualBox.

Ús:  python3 -I munta_video.py <carpeta_sortida> <gravacio.webm> <amplada> <alçada>

Llegeix de la carpeta de sortida:
  passos.tsv   segons_des_de_l'inici <TAB> velocitat <TAB> text   (l'última línia és «FIN»)
  intro.txt    (opcional) text de la pantalla inicial
i hi escriu subtitols.srt i demo.mp4.

Els subtítols van en una franja negra sota la imatge, perquè no tapin el terminal: el vídeo final és
un 20 % més alt que la gravació (1280x800 → 1280x960).

Cada tram s'accelera segons la seva velocitat, però cada subtítol queda com a mínim 4 s en pantalla
i com a màxim 20 s (les esperes llargues s'acceleren soles). Només fa servir la biblioteca estàndard
de Python i ffmpeg (amb libass i libx264). No fa servir cap intèrpret d'ordres (shell).
"""
import pathlib
import subprocess
import sys

INTRO_S = 14.0
MIN_S, MAX_S = 4.0, 20.0
FRANJA = 0.20  # alçada de la franja dels subtítols, respecte a l'alçada de la imatge


def ts(s: float) -> str:
    ms = int(round(s * 1000))
    h, ms = divmod(ms, 3_600_000)
    m, ms = divmod(ms, 60_000)
    s_, ms = divmod(ms, 1000)
    return f"{h:02}:{m:02}:{s_:02},{ms:03}"


def main() -> None:
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    out, rec = pathlib.Path(sys.argv[1]), sys.argv[2]
    w, h = int(sys.argv[3]), int(sys.argv[4])

    files = []
    for linia in (out / "passos.tsv").read_text(encoding="utf-8").splitlines():
        t, v, text = linia.split("\t", 2)
        files.append((float(t), float(v), text))
    fi = next(t for t, _, x in files if x == "FIN")
    passos = [f for f in files if f[2] != "FIN"]

    trams = []
    for i, (t, v, text) in enumerate(passos):
        fi_t = passos[i + 1][0] if i + 1 < len(passos) else fi
        dur = fi_t - t
        if dur <= 0:
            continue
        v = max(1.0, min(v, dur / MIN_S), dur / MAX_S)
        trams.append((t, fi_t, round(v, 3), text))
    if not trams:
        sys.exit("passos.tsv no té cap tram")

    n = len(trams)
    filtre = [f"[0:v]split={n}" + "".join(f"[s{i}]" for i in range(n))]
    for i, (a, b, v, _) in enumerate(trams):
        filtre.append(f"[s{i}]trim=start={a}:end={b},setpts=(PTS-STARTPTS)/{v},"
                      f"scale={w}:{h},fps=25,setsar=1,format=yuv420p[v{i}]")

    intro = out / "intro.txt"
    hi_ha_intro = intro.exists()
    srt, acc = [], (INTRO_S if hi_ha_intro else 0.0)
    for i, (a, b, v, text) in enumerate(trams):
        d = (b - a) / v
        etiqueta = text.replace("   $ ", "\n$ ") + (f"  (×{v:g})" if v > 1 else "")
        srt.append(f"{i + 1}\n{ts(acc)} --> {ts(acc + d)}\n{etiqueta}\n")
        acc += d
    (out / "subtitols.srt").write_text("\n".join(srt), encoding="utf-8")

    entrades = "".join(f"[v{i}]" for i in range(n))
    ordre = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", rec]
    if hi_ha_intro:
        # Una línia buida tancaria el subtítol: es canvia per un espai no separable.
        text = "\n".join(l if l.strip() else " "
                         for l in intro.read_text(encoding="utf-8").strip().splitlines())
        (out / "intro.srt").write_text(f"1\n{ts(0)} --> {ts(INTRO_S)}\n{text}\n", encoding="utf-8")
        ordre += ["-f", "lavfi", "-i", f"color=c=0x1e1e2e:s={w}x{h}:r=25:d={INTRO_S}"]
        # Alignment=9 (numeració SSA antiga): al mig, a l'esquerra.
        filtre.append("[1:v]subtitles=intro.srt:force_style='FontName=DejaVu Sans Mono,FontSize=7.5,"
                      "Alignment=9,MarginL=60,MarginV=40,Outline=0,Shadow=0',setsar=1,format=yuv420p[intro]")
        entrades = "[intro]" + entrades
        n += 1
    filtre.append(f"{entrades}concat=n={n}:v=1:a=0[c]")
    franja = 2 * round(h * FRANJA / 2)  # parell: ho demana yuv420p
    filtre.append(f"[c]pad={w}:{h + franja}:0:0:black,"
                  "subtitles=subtitols.srt:force_style='FontName=DejaVu Sans,FontSize=12,"
                  "Outline=0,Shadow=0,MarginV=6'[o]")
    ordre += ["-filter_complex", ";".join(filtre), "-map", "[o]", "-c:v", "libx264",
              "-preset", "veryfast", "-crf", "23", "-pix_fmt", "yuv420p",
              "-movflags", "+faststart", "demo.mp4"]
    subprocess.run(ordre, cwd=out, check=True)
    print(f"Vídeo: {out / 'demo.mp4'}  ({acc / 60:.1f} min)")


if __name__ == "__main__":
    main()
