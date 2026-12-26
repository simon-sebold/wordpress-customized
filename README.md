# WordPress Customized

Ein angepasstes Docker-Image auf Basis des offiziellen WordPress-Apache-Images. Es ergänzt die PHP-Erweiterung **GMP**, die vom Plugin WP-WebAuthn benötigt wird.

## Funktionen

- Basiert auf dem offiziellen `wordpress`-Image; die konkrete Version wird in der `Dockerfile` festgelegt.
- Installiert und aktiviert die PHP-Erweiterung `gmp`.
- Prüft bereits während des Image-Builds, ob PHP GMP tatsächlich geladen hat.
- Veröffentlichung versionierter Images und des Tags `latest` in der GitHub Container Registry (GHCR) über GitHub Actions.

## Image verwenden

Die Images werden in GHCR veröffentlicht:

```bash
docker pull ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache
docker pull ghcr.io/simon-sebold/wordpress-customized:latest
```

Für reproduzierbare Deployments sollte ein expliziter Versions-Tag oder ein Image-Digest verwendet werden, nicht dauerhaft `latest`.

## Eigenes Image bauen

Im Repository-Verzeichnis:

```bash
docker build -t ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache .
```

GMP im fertigen Image prüfen:

```bash
docker run --rm ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache php -m | grep -i '^gmp$'
```

## Automatischer Build mit GitHub Actions

Der Workflow **Build and publish WordPress image** baut und veröffentlicht das Image bei Pushes auf `main`, wenn sich die `Dockerfile` ändert. Zusätzlich kann er manuell über **Actions → Build and publish WordPress image → Run workflow** gestartet werden.

Die WordPress-Version und PHP-Version werden aus der `FROM`-Zeile der Dockerfile gelesen. Für:

```dockerfile
FROM wordpress:7.2.0-php8.4-apache
```

werden folgende Tags veröffentlicht:

- `ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache`
- `ghcr.io/simon-sebold/wordpress-customized:latest`

Der Workflow benötigt die Berechtigungen `contents: read` und `packages: write`. Das GHCR-Paket muss öffentlich sein, wenn Images ohne Anmeldung heruntergeladen werden sollen.

## Kubernetes

Beispiel für einen Container-Eintrag:

```yaml
containers:
  - name: wordpress
    image: ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache
    imagePullPolicy: IfNotPresent
```

Bei einer bestehenden WordPress-Installation ist zu beachten, dass ein auf `/var/www/html` gemountetes persistentes Volume den Dokumentenstamm des Images überlagern kann. Die PHP-Erweiterung GMP liegt außerhalb dieses Volumes und wird weiterhin vom PHP-Laufzeitumfeld des Containers geladen.

## Prüfen

```bash
php -m | grep -i '^gmp$'
php --ri gmp
```

## Repository und Registry

- GitHub: https://github.com/simon-sebold/wordpress-customized
- Container Registry: https://ghcr.io/simon-sebold/wordpress-customized

## Lizenz

Für dieses Repository ist keine Lizenz festgelegt. Ergänze eine `LICENSE`-Datei, wenn das Projekt unter einer bestimmten Open-Source-Lizenz veröffentlicht werden soll.
