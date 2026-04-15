#!/bin/bash
echo "Uruchamiam Zaawansowany Skaner V2..."
echo "Podążam za przekierowaniami, podmieniam zmienne i analizuję nagłówki."
echo "Proszę czekać, to może potrwać do 15 minut..."

> martwe_linki_v2.log

find packages/ -name "package.mk" | while read -r file; do
    PKG_NAME=$(basename $(dirname "$file"))
    
    # Ręczne wyciąganie głównych zmiennych (ignorowanie logiki bash)
    PKG_VERSION=$(grep "^PKG_VERSION=" "$file" | cut -d'"' -f2 | cut -d"'" -f2)
    RAW_URL=$(grep "^PKG_URL=" "$file" | cut -d'"' -f2 | cut -d"'" -f2)
    PKG_SITE=$(grep "^PKG_SITE=" "$file" | cut -d'"' -f2 | cut -d"'" -f2)
    
    # Pomijamy paczki bez URL (np. pakiety wirtualne jak toolchain)
    if [[ -z "$RAW_URL" ]]; then continue; fi
    
    # Ręczna substytucja najczęstszych zmiennych w EmuELEC
    URL="${RAW_URL//\$\{PKG_VERSION\}/$PKG_VERSION}"
    URL="${URL//\$PKG_VERSION/$PKG_VERSION}"
    URL="${URL//\$\{PKG_NAME\}/$PKG_NAME}"
    URL="${URL//\$PKG_NAME/$PKG_NAME}"
    URL="${URL//\$\{PKG_SITE\}/$PKG_SITE}"
    URL="${URL//\$PKG_SITE/$PKG_SITE}"
    
    # Jeśli link nadal zawiera nierozwiązane zmienne systemowe (np. ${KERNEL_URL})
    if [[ "$URL" == *\$* ]]; then
        echo "[OSTRZEŻENIE - ZŁOŻONA ZMIENNA] Pakiet: $PKG_NAME | URL: $URL" >> martwe_linki_v2.log
        continue
    fi

    # Odpytanie serwera: podążamy za przekierowaniami (-L), wyciągamy tylko nagłówki (-sI)
    HEADERS=$(curl -sIL -m 8 "$URL")
    
    # Wyciągamy OSTATECZNY kod HTTP i Typ Zawartości
    HTTP_CODE=$(echo "$HEADERS" | grep -i "^HTTP/" | tail -n 1 | awk '{print $2}')
    CONTENT_TYPE=$(echo "$HEADERS" | grep -i "^Content-Type:" | tail -n 1 | cut -d' ' -f2- | tr -d '\r')
    
    # Wykrywanie pułapki: "Pobieram archiwum, dostaję stronę HTML"
    IS_FAKE_200=0
    if [[ "$HTTP_CODE" == "200" ]]; then
        if [[ "$URL" == *.tar.* || "$URL" == *.zip || "$URL" == *.xz || "$URL" == *.gz || "$URL" == *.binaries ]]; then
            if [[ "$CONTENT_TYPE" == *"text/html"* ]]; then
                IS_FAKE_200=1
            fi
        fi
    fi

    # Zapisujemy błędy 4xx, 5xx, timeouty (pusty kod) oraz fałszywe 200
    if [[ -z "$HTTP_CODE" || "$HTTP_CODE" =~ ^[45] || "$IS_FAKE_200" == 1 ]]; then
        echo "---------------------------------------------------" | tee -a martwe_linki_v2.log
        if [[ "$IS_FAKE_200" == 1 ]]; then
            echo "[FAŁSZYWE 200 - TO STRONA HTML!] Pakiet: $PKG_NAME" | tee -a martwe_linki_v2.log
        elif [[ -z "$HTTP_CODE" ]]; then
            echo "[TIMEOUT / SERWER LEŻY] Pakiet: $PKG_NAME" | tee -a martwe_linki_v2.log
        else
            echo "[BŁĄD $HTTP_CODE] Pakiet: $PKG_NAME" | tee -a martwe_linki_v2.log
        fi
        echo "Plik: $file" | tee -a martwe_linki_v2.log
        echo "Sprawdzany URL: $URL" | tee -a martwe_linki_v2.log
        echo "Zwrócony format: ${CONTENT_TYPE:-BRAK_ODPOWIEDZI}" | tee -a martwe_linki_v2.log
    fi
done

echo "Skanowanie V2 zakończone. Otwórz: martwe_linki_v2.log"
