# Návrh A – web studijních materiálů v Quarto

Statický web sestavený nástrojem [Quarto](https://quarto.org). Materiály se píší
v Markdownu (`.qmd`) nebo jako Jupyter notebooky. Interaktivní grafy běží přímo
v prohlížeči (Observable JS + Observable Plot) a PDF se generuje ze stejného
zdroje přes Typst (je součástí Quarto, LaTeX není potřeba).

## Struktura

```
_quarto.yml                konfigurace webu (menu, vzhled, patička)
index.qmd                  úvodní stránka
katalog.qmd                katalog s filtry (předmět × téma × typ × čas)
temata.qmd                 matice témat napříč předměty
predmety/*.qmd             stránky předmětů (anotace, osnova, materiály)
materialy/<slug>/index.qmd jeden materiál = jedna složka
materialy/<slug>/nahled.png  náhled pro katalog (cca 600 × 340 px)
_templates/*.ejs           šablony výpisů (katalog, matice témat)
filters/material-meta.lua  panel se štítky a tlačítky ke stažení
assets/styles.scss         vzhled
```

## Jak přidat materiál

1. Zkopírujte libovolnou složku v `materialy/` a přejmenujte ji (bez diakritiky a mezer).
2. Upravte hlavičku `index.qmd`:

   ```yaml
   ---
   title: "Název materiálu"
   description: "Jedna až dvě věty do katalogu."
   image: nahled.png
   predmety: [M8230, M9BCF]          # kódy předmětů
   temata: [Bifurkace, Chaos]        # viz seznam níže
   typ: [Výklad, Interaktivní]       # Interaktivní | Výklad | Notebook | PDF | Příklady
   cas: [Diskrétní]                  # Diskrétní | Spojitý
   uroven: Základní                  # Základní | Pokročilá
   ke-stazeni:                       # volitelné – tlačítka ke stažení
     - soubor: muj-notebook.ipynb
       popis: "Jupyter notebook (.ipynb)"
   ---
   ```

3. Hotovo – katalog, stránka předmětu i matice témat se aktualizují samy.

**Témata** (sdílená všemi předměty – při přidání nového tématu stačí ho začít používat):
Diferenční rovnice · Lineární systémy · Populační modely · Pevné body a stabilita ·
Periodické orbity · Bifurkace · Chaos · Fraktály · Komplexní dynamika

> Pozor na překlepy – „Bifurkace“ a „bifurkace“ jsou pro web dvě různá témata.
> (Návrh B tohle hlídá automaticky schématem.)

### Typy obsahu

| Chci… | Jak |
|---|---|
| interaktivní graf | blok ```` ```{ojs} ```` – viz `materialy/logisticke-zobrazeni/` |
| PDF ke stažení | do hlavičky `format: typst` + odkaz `index.pdf` v `ke-stazeni` – viz `materialy/stabilita-priklady/` |
| notebook ke stažení + ukázka grafů na webu | notebook uložit **se spuštěnými výstupy**, na webu vložit `{{< embed soubor.ipynb#label >}}` – viz `materialy/leslieho-model/` |
| skrývané řešení | `::: {.callout-tip collapse="true"}` |
| vzorce | LaTeX mezi `$…$` / `$$…$$` |

Notebook se na webu nespouští. Quarto z něj ale vytvoří statický náhled
(`*-preview.html`), takže si ho studující můžou prohlédnout i bez stažení.

## Lokální náhled

```bash
quarto preview        # živý náhled s automatickým obnovováním
quarto render         # sestaví web do složky _site/
```

Quarto lze nainstalovat i bez administrátorských práv: na
<https://quarto.org/docs/download/> stáhněte variantu `.zip` a rozbalte ji.
Python ani Jupyter k sestavení potřeba nejsou (notebooky se nespouští).

## Zveřejnění

- **GitHub Pages:** `.github/workflows/publish.yml` sestaví a zveřejní web po
  každém pushi do `main`. V repozitáři nastavte *Settings → Pages → Source: GitHub Actions*.
- **GitLab Pages:** `.gitlab-ci.yml` (pro GitLab, který má Pages povolené).
- **Jakýkoli webový server:** stačí nahrát obsah složky `_site/` – jsou to jen statické soubory.

Pokud web neběží v kořeni domény (např. `https://org.github.io/repozitar/`), funguje
bez úprav, protože Quarto používá relativní odkazy. Pro správné odkazy ve vyhledávání
a sdílení doplňte `site-url` v `_quarto.yml`.
