#!/bin/bash
# Testit reverse-ohjelmalle. Ajo: bash tests.sh
# (ohjelma pitää ensin kääntää: gcc -Wall -Wextra -o reverse reverse.c)

cd "$(dirname "$0")" || exit 1
PASS=0
FAIL=0

ok()   { echo "OK    $1"; PASS=$((PASS+1)); }
fail() { echo "FAIL  $1"; FAIL=$((FAIL+1)); }

# Tarkistaa, että ohjelma antaa tietyn virheilmoituksen ja paluukoodin 1.
# Käyttö: check_error "nimi" "odotettu viesti" argumentit...
check_error() {
    local name="$1" expected="$2"
    shift 2
    local msg
    msg=$(./reverse "$@" 2>&1 >/dev/null </dev/null)
    local code=$?
    if [ "$msg" == "$expected" ] && [ $code -eq 1 ]; then ok "$name"; else fail "$name"; fi
}

# Testidata
printf 'hello\nthis\nis\na file\n' > t_in.txt
printf 'a file\nis\nthis\nhello\n' > t_expected.txt

# 1. Yksi argumentti: tiedosto -> stdout
./reverse t_in.txt > t_out.txt
diff -q t_out.txt t_expected.txt >/dev/null && ok "1 argumentti" || fail "1 argumentti"

# 2. Kaksi argumenttia: tiedosto -> tiedosto
./reverse t_in.txt t_out2.txt
diff -q t_out2.txt t_expected.txt >/dev/null && ok "2 argumenttia" || fail "2 argumenttia"

# 3. Ei argumentteja: stdin -> stdout
./reverse < t_in.txt > t_out3.txt
diff -q t_out3.txt t_expected.txt >/dev/null && ok "stdin" || fail "stdin"

# 4. Sama tiedosto syötteenä ja tulosteena (suoraan, polun kautta ja symlinkillä)
check_error "sama tiedosto" "Input and output file must differ" t_in.txt t_in.txt
check_error "sama tiedosto ./polulla" "Input and output file must differ" t_in.txt ./t_in.txt
ln -sf t_in.txt t_link.txt
check_error "sama tiedosto symlinkillä" "Input and output file must differ" t_in.txt t_link.txt
# Syötetiedoston sisällön pitää säilyä ennallaan
printf 'hello\nthis\nis\na file\n' | diff -q - t_in.txt >/dev/null \
    && ok "syöte ei tuhoutunut" || fail "syöte ei tuhoutunut"

# 5. Virheelliset tiedostot
check_error "syötetiedostoa ei ole" "error: cannot open file 'ei_ole.txt'" ei_ole.txt
check_error "tulostiedostoa ei voi avata" \
    "error: cannot open file '/olematon_kansio/out.txt'" t_in.txt /olematon_kansio/out.txt

# 6. Liikaa argumentteja
check_error "liikaa argumentteja" "usage: reverse <input> <output>" a b c

# 7. Viimeiseltä riviltä puuttuu rivinvaihto
printf 'a\nb' | ./reverse > t_out4.txt
printf 'b\na\n' | diff -q - t_out4.txt >/dev/null && ok "ei loppurivinvaihtoa" || fail "ei loppurivinvaihtoa"

# 8. Tyhjä tiedosto
: > t_empty.txt
./reverse t_empty.txt > t_out5.txt
[ ! -s t_out5.txt ] && ok "tyhjä tiedosto" || fail "tyhjä tiedosto"

# 9. Erittäin pitkä rivi (10 miljoonaa merkkiä + rivinvaihto)
head -c 10000000 /dev/zero | tr '\0' 'x' > t_long.txt
echo >> t_long.txt
SIZE=$(./reverse t_long.txt | wc -c)
[ "$SIZE" -eq 10000001 ] && ok "pitkä rivi" || fail "pitkä rivi"

# 10. Erittäin pitkä tiedosto (miljoona riviä), vertailu valmiiseen tac-komentoon
seq 1 1000000 > t_big.txt
diff -q <(./reverse t_big.txt) <(tac t_big.txt) >/dev/null && ok "pitkä tiedosto" || fail "pitkä tiedosto"

# Siivous
rm -f t_*.txt

echo "-----------------------------"
echo "Läpäisty: $PASS, epäonnistui: $FAIL"
[ $FAIL -eq 0 ]
