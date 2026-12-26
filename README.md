# WordPress Customized

Ein angepasstes Docker-Image auf Basis des offiziellen WordPress-Apache-Images. Es ergänzt die PHP-Erweiterung **GMP**, die vom Plugin WP-WebAuthn benötigt wird.

## Funktionen

- Basiert auf dem offiziellen `wordpress`-Image; die konkrete Version wird in der `Dockerfile` festgelegt.
- Installiert und aktiviert die PHP-Erweiterung `gmp`.
- Installiert WP-CLI für die Plugin-Verwaltung beim Deployment.
- Entfernt die mit dem offiziellen WordPress-Image ausgelieferten Plugins und Themes aus dem Image.
- Plugins und Themes werden ausschließlich durch den Kubernetes-Init-Container bereitgestellt.
- Prüft bereits während des Image-Builds, ob GMP und WP-CLI verfügbar sind und die gebündelten Plugin-/Theme-Verzeichnisse entfernt wurden.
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

GMP und WP-CLI im fertigen Image prüfen:

```bash
docker run --rm ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache php -m | grep -i '^gmp$'
docker run --rm --entrypoint wp ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache --info --allow-root
```

Prüfen, dass keine mitgelieferten Plugins und Themes vorhanden sind:

```bash
docker run --rm --entrypoint sh ghcr.io/simon-sebold/wordpress-customized:7.2.0-php8.4-apache -c 'test ! -e /usr/src/wordpress/wp-content/plugins && test ! -e /usr/src/wordpress/wp-content/themes'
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

Plugins und Themes werden beim Deployment durch den Kubernetes-Init-Container in das persistente `wp-content`-Volume synchronisiert bzw. installiert. Das Image liefert dafür keine Standard-Plugins oder Standard-Themes mit.

Bei einer bestehenden WordPress-Installation überlagert ein auf `/var/www/html/wp-content` gemountetes persistentes Volume den entsprechenden Inhalt des Images. Bereits im PVC vorhandene Plugins und Themes werden durch das Entfernen aus dem Image nicht gelöscht; ein bestehendes Volume muss daher separat einmalig bereinigt werden.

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
