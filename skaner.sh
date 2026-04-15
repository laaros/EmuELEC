#!/bin/bash
echo "Rozpoczynam skanowanie repozytorium w poszukiwaniu martwych linków..."
echo "To potrwa kilka-kilkanaście minut (zależnie od łącza). Wyniki trafią do: martwe_linki.log"

# Czyścimy stary plik z logami
> martwe_linki.log

# Znajdujemy wszystkie pliki konfiguracyjne
find packages/ -name "package.mk" | while read -r file; do
    (
        # Uruchamiamy w subshellu, żeby uniknąć mieszania zmiennych między pakietami
        PKG_NAME=$(basename $(dirname "$file"))
        
        # Wczytujemy plik ignorując błędy systemu budowania
        source "$file" 2>/dev/null
        
        # Jeśli link istnieje i zaczyna się od http/https
        if [[ -n "$PKG_URL" && "$PKG_URL" == http* ]]; then
            # Odpytujemy serwer (timeout 5 sekund)
            status=$(curl -o /dev/null --silent --head --write-out '%{http_code}' --max-time 5 "$PKG_URL")
            
            # Kody 200 (OK), 301/302 (Przekierowania) są poprawne. Reszta to błędy.
            if [[ "$status" != "200" && "$status" != "301" && "$status" != "302" && "$status" != "304" ]]; then
                echo "[BŁĄD $status] Pakiet: $PKG_NAME | Plik: $file" | tee -a martwe_linki.log
                echo "      URL: $PKG_URL" | tee -a martwe_linki.log
                echo "---------------------------------------------------" | tee -a martwe_linki.log
            fi
        fi
    )
done

echo "Skanowanie zakończone. Sprawdź plik martwe_linki.log."
