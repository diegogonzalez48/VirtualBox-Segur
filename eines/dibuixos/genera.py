"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def per_dins():
    d = Dibuix("demo-per-dins", 470, "Com es grava una demostració sense tocar el teclat",
        "L'amfitrió copia els fitxers a la màquina, obre un terminal i, per a cada pas, envia només un número de línia. La màquina executa aquella línia i deixa el resultat en un fitxer. Amb l'hora de cada pas es munta el vídeo amb subtítols.")
    d.pc(110, 92, BLAU); d.text(110, 136, "Amfitrió", 15, pes=700); d.text(110, 154, "demo-vbox.sh", 13, SUAU, mono=True); d.pc(690, 92, TEAL); d.text(690, 136, "Màquina virtual", 15, pes=700); d.text(690, 154, "executa.sh", 13, SUAU, mono=True)
    for x in (110, 690): d.linia([(x, 164), (x, 348)], VORA, 2, "5 5")
    for i, (a, t, s, c) in enumerate(((1, "copia els fitxers", "ordres.txt, executa.sh", BLAU), (1, "prepara", "sudo temporal i terminal visible", BLAU), (1, "escriu «3» a la cua", "només un número, mai una ordre", TARONJA), (0, "fet.3 amb el codi de sortida", "0 vol dir que ha anat bé", TEAL))):
        y = 188 + i * 46; x1, x2 = (112, 686) if a else (688, 114); d.linia([(x1, y), (x2, y)], c, 2.8, fletxa=True); d.etiqueta(400, y - 1, t, c, FONS, 14); d.numero(146 if a else 654, y, i + 1, c); d.text(400, y + 26, s, 13, SUAU)
    d.cadena(384, (("g", "passos.tsv", "hora de cada pas"), ("l", "munta_video.py", "retalla i subtitula"), ("t", "demo.mp4", "amb subtítols")), 52, 110, 690, 40)
    d.nota(416, "Va per guestcontrol: no cal xarxa ni SSH. Calen les Guest Additions i un compte de la màquina.")
    return d


def cami_maquina():
    d = Dibuix("cami-maquina", 300, "D'una ordre a un vídeo",
        "Es crea la màquina amb VBoxManage, s'instal·la sola, s'hi posen les Guest Additions, s'hi executen ordres amb guestcontrol, es grava i es munta el vídeo.")
    d.cadena(112, (("g", "createvm", "crear"), ("b", "unattended", "s'instal·la sola"), ("b", "Guest Additions", "ho fan possible"), ("t", "guestcontrol", "ordres a dins"), ("l", "gravació", "pantalla a .webm")), 78, 28, 772, 20)
    d.caixa(28, 172, 744, 38, TARONJA_C, TARONJA, 8); d.text(400, 197, "Fes una instantània aquí: si la demo surt malament, es torna enrere i es repeteix igual", 14, TARONJA, pes=600); d.linia([(400, 170), (400, 153)], TARONJA, 2.6, fletxa=True)
    d.nota(226, "Tot es pot fer des d'un guió. Així la demostració es pot refer quan surti una versió nova,", "i una altra persona la pot repetir exactament igual.")
    return d


desa(cami_maquina, per_dins)
