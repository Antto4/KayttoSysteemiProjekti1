# Projekti 1: Warmup to C and Unix programming

## Kuvaus
	reverse-ohjelma lukee tekstiä ja tulostaa rivit käänteisessä järjestyksessä.

## Kääntäminen
	gcc -Wall -Wextra -o reverse reverse.c

## Käyttö
	./reverse                       # stdin -> stdout
	./reverse input.txt             # tiedosto -> stdout
	./reverse input.txt output.txt  # tiedosto -> tiedosto

## Toteutus
- Rivit luetaan getline()-funktiolla, joka varaa muistin dynaamisesti,
  joten rivin pituutta ei rajoiteta.
- Rivit tallennetaan linkitettyyn listaan malloc():lla, joten tiedoston
  pituutta ei rajoiteta. Uusi rivi lisätään listan alkuun, jolloin lista
  on valmiiksi käänteisessä järjestyksessä.
- Muisti vapautetaan tulostuksen yhteydessä (valgrind: ei vuotoja).

## Virhetilanteet (kaikki virheet stderr-virtaan, paluukoodi 1)
Tilanne | Ilmoitus |
- Liikaa argumentteja | usage: reverse <input> <output> |
- Tiedostoa ei voi avata | error: cannot open file 'nimi' |
- Syöte = tuloste | Input and output file must differ |
- malloc epäonnistuu | malloc failed |

## Lisäoletukset
- Sama tiedosto tunnistetaan stat()-funktion laite- ja inode-tiedoilla,
  ei vain nimen perusteella. Tarkistus tehdään ennen tulostiedoston avausta,
  jotta syötetiedosto ei tyhjene.
- Jos syötteen viimeinen rivi ei pääty rivinvaihtoon, ohjelma lisää sen
  tulosteeseen. Muuten kaksi riviä yhdistyisi samalle riville.
- Tyhjä syöte tuottaa tyhjän tulosteen ja paluukoodin 0.
- Myös getline()-funktion muistinvarauksen epäonnistuminen (ENOMEM)
  käsitellään viestillä "malloc failed".
- Syötteen oletetaan olevan tekstiä (ei NUL-merkkejä).

## Testaus
	bash tests.sh
