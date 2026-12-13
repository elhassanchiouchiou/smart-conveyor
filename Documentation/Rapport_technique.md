# SMART-CONVEYOR — Rapport technique
**Auteur : Elhassan Chiouchiou — Master Smart Industry**  
**Version : V1.0 — prototype pédagogique**

## 1. Objectif
Concevoir une commande séquentielle de convoyeur avec tri, comptage, détection de blocage et supervision SCADA. La commande est exécutée sur un FPGA réel ; les capteurs, produits et actionneurs industriels sont représentés par les interrupteurs et voyants de la carte.

## 2. Architecture
```mermaid
flowchart LR
 A[Boutons et interrupteurs] --> B[FPGA Artix-7]
 B --> C[Voyants et afficheurs]
 B -->|USB UART| D[Serveur Python]
 D -->|HTTP JSON| E[SCADA local]
 F[Simulation JavaScript] --> G[Site public]
```
Matériel : Digilent Nexys 4 DDR, xc7a100tcsg324-1, horloge 100 MHz. Outils : Vivado 2018.1, Verilog, Python 3, pyserial, HTML/CSS/JavaScript.

## 3. Entrées et sorties
| Signal | Fonction |
|---|---|
| BTNU / BTND / BTNC | Démarrage / arrêt / réinitialisation |
| SW0 / SW1 | Entrée / sortie du produit |
| SW2 | Qualité : 0 conforme, 1 rejet |
| SW3 | Urgence simulée |
| LED0 / LED1 | Moteur / actionneur de rejet |
| LED2 à LED4 | États des capteurs |
| LED5 / LED6 / LED7 | Produit en cours / blocage / urgence |
| LED11 | Limite du compteur |
| LED12 à LED15 | Arrêt / marche / défaut / alimentation logique |
| 7-segments | Total à gauche, rejets à droite |

## 4. Commande et traitement
La FSM globale comporte les états arrêt, marche et défaut. Le défaut est mémorisé ; le réarmement exige la désactivation de l'urgence et RESET, suivi d'un nouveau START. Les boutons et capteurs ordinaires sont filtrés sur 20 ms. Un seul produit est suivi par cycle. Le front montant d'entrée ouvre le cycle ; celui de sortie déclenche le comptage et l'évaluation de SW2. Un rejet active LED1 et suspend le moteur pendant une seconde de marche. Sans sortie après 15 secondes de marche, un défaut de blocage est généré. L'arrêt normal suspend le cycle. Les compteurs saturent à 9999 ; les pièces conformes sont calculées par différence. L'acquittement d'un défaut conserve les compteurs ; RESET à l'arrêt les efface.

## 5. Communication et supervision
UART 115200 bauds, 8N1, transmission nominale 10 Hz. Trame binaire de 11 octets : AA 55, numéro de séquence uint16, total uint16, rejets uint16, indicateurs uint16 (little-endian), XOR des huit octets utiles. Les indicateurs correspondent aux bits des LED. Le serveur local fournit `/api` (JSON), `/csv` (historique récent) et `/` (interface HTML). La supervision est en lecture seule ; les commandes restent dans le FPGA. Le journal enregistre les changements d'état observés. Le mode public utilise des données synthétiques, sans connexion matérielle.

## 6. Indicateurs expérimentaux
Disponibilité = temps RUN / temps connecté observé ; performance = durée idéale du cycle × production de session / temps RUN ; qualité de session = conformes de session / total de session ; TRS = produit des trois ratios. Les compteurs de session sont relatifs à une référence initiale. RUN inclut le tri. Le cycle idéal doit être renseigné et justifié ; une performance supérieure à 100 % appelle une vérification. Ces hypothèses ne constituent pas une mesure industrielle certifiée.

## 7. Résultats observés
| Observation | Total | Conformes | Rejets | Qualité totale |
|---|---:|---:|---:|---:|
| Interface initiale | 9 | 7 | 2 | 77,8 % |
| Interface PRO | 22 | 16 | 6 | 72,7 % |

La capture PRO indique également 18 133 trames reçues, zéro trame manquante et zéro checksum invalide selon les compteurs affichés. Le journal montre des activations et désactivations du rejet. La disponibilité affichée de 99,6 % correspond à 1817,0 s RUN sur 1823,7 s observées ; la performance et le TRS ne sont pas renseignés sur cette capture. La qualité de session (66,7 %) utilise une référence différente du total. Ces observations ne démontrent pas une fiabilité absolue ni la performance d'un convoyeur physique.

## 8. Reproduction
1. Créer un projet RTL Verilog pour xc7a100tcsg324-1 dans Vivado. Ajouter les sources du dossier FPGA et le XDC ; sélectionner conveyor_top comme top.
2. Générer le bitstream et programmer la carte. Désactiver SW3, acquitter un éventuel défaut et démarrer.
3. Depuis Backend, exécuter `python -m pip install -r requirements.txt`, puis `python scada.py --port COM8 --http 8000` (adapter le port COM).
4. Ouvrir http://127.0.0.1:8000. Tester une entrée puis une sortie avec SW2=0, puis avec SW2=1. Ramener SW0 et SW1 à zéro entre les produits. Tester le blocage sans sortie pendant 15 s et l'urgence simulée. Vérifier les compteurs, voyants et événements.

## 9. Limites et perspectives
Le suivi de position est illustratif et déduit des signaux logiques ; aucun mouvement physique n'est mesuré. Le serveur observe les états à une cadence limitée et ne garantit pas la capture de chaque transition. Le XOR ne détecte pas toutes les corruptions possibles. Les compteurs et événements ne constituent pas un stockage industriel persistant. Une validation complète des scénarios, des temporisations et du TRS, puis l'intégration de capteurs et actionneurs réels avec protections adaptées, sont des perspectives. L'urgence simulée n'est pas un dispositif de sécurité certifié.

## 10. Liens
- Dépôt : https://github.com/elhassanchiouchiou/smart-conveyor
- Site prévu : https://elhassanchiouchiou.github.io/smart-conveyor/
