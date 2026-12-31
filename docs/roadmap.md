# Roadmap di Rainbow Round

L'unico elenco di lavoro del progetto, come in Low End: dice **cosa si prende da Low End, cosa no e in che ordine**. Cosa fa l'app sta nel [README](../README.md), com'è fatta la grafica in [style.md](style.md), le regole in [CLAUDE.md](../CLAUDE.md). Proposta del 31 dicembre 2026, da confermare con Luigi.

## L'idea in una frase

Rainbow Round è **un quadrante di Low End con i colori**: stesso cerchio, stesso centro, stesse impostazioni, ma colori suoi. Low End è uno strumento per musicisti, con molti comandi; qui ne resta uno solo.

Tre colori con un significato fisso:

- **il colore del tocco** (grigio chiaro nel tema Antracite): quello che si tocca (il centro con l'orecchio);
- **il colore chiaro**: quello che è attivo (la nota da suonare adesso, la stella);
- **un colore dell'arcobaleno**: sempre e solo una nota.

## Cosa si prende da Low End

| Da Low End | In Rainbow Round |
| --- | --- |
| Un tema fatto di pochi colori, da cui nascono tutte le sfumature | uguale, con quattro temi da scegliere nelle impostazioni |
| Material 3 Expressive (`material_ui`), Flutter 3.50.4 | uguale |
| Il quadrante: anello da 0,55 a 0,97 del raggio, centro da 0,52, angoli morbidi | uguale, con sette spicchi |
| Quello che è spento è solo un bordo | il cerchio quando non si può suonare |
| Le caselle non cambiano misura quando si accendono | uguale: cambia il colore, niente si muove |
| Impostazioni a gruppi, con un menu per ogni scelta | uguali, tutte in maiuscolo |
| Foglio di stile, prove di contrasto e di accessibilità | uguali, più piccoli |
| Icona, apertura, pubblicazione sul Play Store, web app | tappe 2 e 4 |

## Cosa non si prende, perché va contro i tre principi

- **Il bronzo e l'ebano**: non adatti a un'app per bambini (Luigi, 31/12). Al loro posto l'antracite, neutro, e tre blu scurissimi, riposanti per gli occhi.
- **Le schede e lo scorrimento laterale**: qui c'è una schermata sola.
- **Le tre righe di comandi sotto il cerchio**: resta solo la riga della sequenza, che si guarda e non si tocca.
- **L'ingranaggio che si apre con un tocco**: qui va tenuto premuto, perché un bambino non lo apra per caso.
- **Avvisi, guida al primo avvio, feste sul logo**: cose che compaiono da sole.
- **Dissolvenze tra una nota e l'altra**: qui il cambio è netto.
- **Le azioni per gli assistenti e le sei lingue**: non ora; bastano italiano e inglese.

Il codice in comune si **copia**, non si mette in una libreria condivisa: Low End cambia ogni giorno, e una modifica pensata per i musicisti non deve cambiare l'app del bambino senza che lo si decida.

## In ordine

1. **La base di Low End** (fatta sul ramo, da provare): tema, cerchio, puntini, impostazioni, prove.
2. **L'identità**: un'icona propria (oggi c'è ancora quella di Flutter) e l'apertura senza lampi. Proposta: il cerchio dei sette colori sul fondo del tema scelto.
3. **I brani**: una decina di melodie vere sulle sette note, al posto delle sequenze a caso. Lo stesso gioco, lo stesso schermo; il brano si sceglie nelle impostazioni.
4. **La pubblicazione**: firma, scheda del Play Store e test interno, con i flussi di lavoro di Low End.

## Da decidere

- **Il tema con cui l'app parte**: antracite per ora; quelli non scelti si tengono nelle impostazioni o si tolgono?
- **Lo xilofono**: resta come seconda forma o si toglie? Era una prova, e il terzo principio dice "mai due modi per la stessa cosa".

## Idee, non ora

- I livelli 2 e 3 dei puntini (che svaniscono, poi a memoria).
- Il percorso dai colori alle note.
