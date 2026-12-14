# 6 · Seguretat

## Model d'amenaces (què protegim i de què)

| Risc | Mesura |
| --- | --- |
| Paquet de VirtualBox manipulat | Repositori d'Oracle amb `signed-by` i empremta de la clau comprovada |
| ISO manipulada o corrupta | SHA-256 contra el `SHA256SUMS` oficial, baixat per HTTPS |
| La contrasenya de la màquina es filtra | Aleatòria, en un fitxer 600; mai com a argument; es filtra de la sortida de VirtualBox |
| La màquina llegeix el que copies a l'amfitrió | Porta-retalls i arrossegar desactivats |
| Algú de la xarxa entra a la màquina | Xarxa NAT, sense ports reenviats |
| `sudo` sense contrasenya es queda per sempre | Només durant la demo; el guió l'esborra abans d'apagar |
| Inici de sessió automàtic | Només a la màquina de proves; mai en un equip real |
| Telemetria del convidat | Ubuntu Insights rebutjat (`ubuntu-insights consent -s=false`) |
| Extension Pack desfasat o innecessari | Desinstal·lar-lo si no cal; el guió avisa si no coincideix |

## Llista de comprovació

- [ ] `VBoxManage --version` és l'última de la branca 7.2 (`apt-cache policy virtualbox-7.2`).
- [ ] L'Extension Pack o no hi és, o té exactament la mateixa versió.
- [ ] La ISO passa `sha256sum -c`.
- [ ] Cap contrasenya en guions, historial (`history | grep -i pass`) ni captures.
- [ ] `.gitignore` exclou ISOs, vídeos i fitxers `clau-*`.
- [ ] Les màquines de prova s'esborren quan ja no calen (`--esborra`).
