#!/bin/bash
echo "Uruchamiam Pełnego Audytora z podsumowaniem końcowym..."
echo "Skanuję 649 plików. Proszę o cierpliwość (zajmie to kilka/kilkanaście minut)."

FILE_DEAD="martwe_linki_raport.log"
FILE_OK="dzialajace_linki.log"

# Czyszczenie starych logów
> "$FILE_DEAD"
> "$FILE_OK"

find packages/ -name "package.mk" | while read -r file; do
    PKG_NAME=$(basename $(dirname "$file"))
    
    # Agresywne wyciąganie zmiennych (ignoruje formatowanie programisty)
    PKG_VERSION=$(grep "^PKG_VERSION=" "$file" | head -n 1 | sed -E "s/^PKG_VERSION=[\"']?([^\"']+)[\"']?.*/\1/")
    RAW_URL=$(grep "^PKG_URL=" "$file" | head -n 1 | sed -E "s/^PKG_URL=[\"']?([^\"']+)[\"']?.*/\1/")
    PKG_SITE=$(grep "^PKG_SITE=" "$file" | head -n 1 | sed -E "s/^PKG_SITE=[\"']?([^\"']+)[\"']?.*/\1/")
    
    # Pomijamy paczki bazowe/wirtualne
    if [[ -z "$RAW_URL" ]]; then continue; fi
    
    # Podmiana zmiennych
    URL="$RAW_URL"
    for i in {1..3}; do
        [[ -n "$PKG_VERSION" ]] && URL="${URL//\$\{PKG_VERSION\}/$PKG_VERSION}"
        [[ -n "$PKG_VERSION" ]] && URL="${URL//\$PKG_VERSION/$PKG_VERSION}"
        [[ -n "$PKG_NAME" ]] && URL="${URL//\$\{PKG_NAME\}/$PKG_NAME}"
        [[ -n "$PKG_NAME" ]] && URL="${URL//\$PKG_NAME/$PKG_NAME}"
        [[ -n "$PKG_SITE" ]] && URL="${URL//\$\{PKG_SITE\}/$PKG_SITE}"
        [[ -n "$PKG_SITE" ]] && URL="${URL//\$PKG_SITE/$PKG_SITE}"
    done
    
    # Pomijamy linki, których skrypt bashowy nie złoży z powodu uwikłania w inne pliki
    if [[ "$URL" == *\$* ]]; then
        continue
    fi

    # Odpytywanie serwera
    HEADERS=$(curl -sIL -m 7 "$URL")
    HTTP_CODE=$(echo "$HEADERS" | grep -i "^HTTP/" | tail -n 1 | awk '{print $2}')
    CONTENT_TYPE=$(echo "$HEADERS" | grep -i "^Content-Type:" | tail -n 1 | awk '{print $2}' | tr -d '\r')
    
    IS_FAKE_200=0
    if [[ "$HTTP_CODE" == "200" ]]; then
        if [[ "$URL" == *.tar.* || "$URL" == *.zip || "$URL" == *.xz || "$URL" == *.gz ]]; then
            if [[ "$CONTENT_TYPE" == *"text/html"* ]]; then
                IS_FAKE_200=1
            fi
        fi
    fi

    # Segregacja wyników w locie
    if [[ -z "$HTTP_CODE" || "$HTTP_CODE" =~ ^[45] || "$IS_FAKE_200" == 1 ]]; then
        if [[ "$IS_FAKE_200" == 1 ]]; then
            echo "[FAŁSZYWE 200] $PKG_NAME | $URL" >> "$FILE_DEAD"
        elif [[ -z "$HTTP_CODE" ]]; then
            echo "[TIMEOUT/PADŁ] $PKG_NAME | $URL" >> "$FILE_DEAD"
        else
            echo "[BŁĄD $HTTP_CODE] $PKG_NAME | $URL" >> "$FILE_DEAD"
        fi
    else
        echo "[OK $HTTP_CODE] $PKG_NAME" >> "$FILE_OK"
    fi
done

# ==========================================
# PODSUMOWANIE WYŚWIETLANE BEZPOŚREDNIO NA EKRANIE
# ==========================================
echo ""
echo "================================================================"
echo "                   WYNIKI AUDYTU REPOZYTORIUM                   "
echo "================================================================"

DEAD_COUNT=$(wc -l < "$FILE_DEAD" 2>/dev/null || echo 0)
OK_COUNT=$(wc -l < "$FILE_OK" 2>/dev/null || echo 0)

if [[ "$DEAD_COUNT" -gt 0 ]]; then
    echo "❌ ZNALEZIONO MARTWE PAKIETY ($DEAD_COUNT):"
    echo "----------------------------------------------------------------"
    cat "$FILE_DEAD"
    echo "----------------------------------------------------------------"
    echo "Powyższe linki zatrzymają kompilację. Przygotuj dla nich pliki w sources/."
else
    echo "✅ SUKCES! Nie znaleziono żadnych martwych linków do pobrania."
fi

echo "✅ Sprawdzonych i działających linków (200 OK / 301 Redirect): $OK_COUNT"
echo "================================================================"
