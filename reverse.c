/*
 * reverse.c - Tulostaa syötteen rivit käänteisessä järjestyksessä.
 *
 * Käyttö:
 *   ./reverse                      (luetaan stdin, kirjoitetaan stdout)
 *   ./reverse input.txt            (luetaan tiedosto, kirjoitetaan stdout)
 *   ./reverse input.txt output.txt (luetaan tiedosto, kirjoitetaan tiedostoon)
 *
 */

/* Tarvitaan, jotta getline() on varmasti käytettävissä */
#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>

/* Linkitetyn listan solmu: yksi rivi tekstiä ja osoitin seuraavaan solmuun */
typedef struct Node {
    char *line;
    struct Node *next;
} Node;

/* Tulostaa virheilmoituksen muistinvarauksen epäonnistumisesta ja lopettaa */
static void die_malloc(void)
{
    fprintf(stderr, "malloc failed\n");
    exit(1);
}

/* Avaa tiedoston. Jos avaus epäonnistuu, tulostaa virheen ja lopettaa. */
static FILE *open_or_die(const char *name, const char *mode)
{
    FILE *fp = fopen(name, mode);
    if (fp == NULL) {
        fprintf(stderr, "error: cannot open file '%s'\n", name);
        exit(1);
    }
    return fp;
}

/*
 * Tarkistaa, onko tulostiedosto sama tiedosto kuin jo avattu syötetiedosto.
 * Palauttaa 1, jos tiedostot ovat samat, muuten 0.
 */

static int same_file(FILE *in, const char *out_name)
{
    struct stat in_stat, out_stat;

    if (fstat(fileno(in), &in_stat) != 0)
        return 0;

    if (stat(out_name, &out_stat) != 0)
        return 0;

    return in_stat.st_dev == out_stat.st_dev &&
           in_stat.st_ino == out_stat.st_ino;
}

int main(int argc, char *argv[])
{
    FILE *in = stdin;
    FILE *out = stdout;
    Node *head = NULL;

    /* 1. Argumenttien tarkistus: enintään kaksi argumenttia sallitaan */
    if (argc > 3) {
        fprintf(stderr, "usage: reverse <input> <output>\n");
        exit(1);
    }

    /* 2. Syötetiedoston avaus (jos annettu) */
    if (argc >= 2)
        in = open_or_die(argv[1], "r");

    /* 3. Tulostiedosto (jos annettu). Samuus tarkistetaan ENNEN avausta,
     *    koska avaus "w"-tilassa tyhjentäisi tiedoston sisällön. */
    if (argc == 3) {
        if (same_file(in, argv[2])) {
            fprintf(stderr, "Input and output file must differ\n");
            exit(1);
        }
        out = open_or_die(argv[2], "w");
    }

    /* 4. Luetaan kaikki rivit listaan */
    while (1) {
        Node *n = malloc(sizeof(Node));
        if (n == NULL)
            die_malloc();

        n->line = NULL;
        n->next = NULL;
        size_t cap = 0;

        errno = 0;
        ssize_t r = getline(&n->line, &cap, in);
        if (r == -1) {
            int err = errno;
            free(n->line);
            free(n);
            if (err == ENOMEM)
                die_malloc();
            break;
        }

        /* Lisätään solmu listan alkuun -> järjestys kääntyy */
        n->next = head;
        head = n;
    }

    /* 5. Tulostetaan lista alusta loppuun ja vapautetaan muisti samalla. */
    Node *cur = head;
    while (cur != NULL) {
        size_t len = strlen(cur->line);
        fputs(cur->line, out);

        /* Jos syötteen viimeiseltä riviltä puuttui rivinvaihto, lisätään se,
         * ettei rivit yhdisty toisiinsa tulosteessa. */
        if (len == 0 || cur->line[len - 1] != '\n')
            fputc('\n', out);

        Node *next = cur->next;
        free(cur->line);
        free(cur);
        cur = next;
    }

    /* 6. Suljetaan tiedostot */
    if (in != stdin)
        fclose(in);
    if (out != stdout)
        fclose(out);

    return 0;
}
