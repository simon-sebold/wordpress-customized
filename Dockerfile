FROM wordpress:7.2.0-php8.4-apache

USER root

# GMP is required by WP-WebAuthn. Build the PHP extension against libgmp.
# WP-CLI is used by the deployment startup command to manage configured plugins.
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libgmp-dev \
    && docker-php-ext-install gmp \
    && curl --fail --location --retry 3 --silent --show-error \
      https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
      --output /usr/local/bin/wp \
    && chmod 0755 /usr/local/bin/wp \
    && apt-get purge -y --auto-remove libgmp-dev \
    && rm -rf /var/lib/apt/lists/*

# Plugins and themes are managed by the Kubernetes init container.
# Remove the defaults from the source tree used by the official entrypoint
# so they are not copied into a newly initialized WordPress document root.
RUN rm -rf \
    /usr/src/wordpress/wp-content/plugins \
    /usr/src/wordpress/wp-content/themes \
    && test ! -e /usr/src/wordpress/wp-content/plugins \
    && test ! -e /usr/src/wordpress/wp-content/themes

# Fail the image build if GMP or WP-CLI is unavailable.
RUN php -m | grep -qi '^gmp$' \
    && wp --info --allow-root

LABEL org.opencontainers.image.source="https://github.com/simon-sebold/wordpress-customized"
