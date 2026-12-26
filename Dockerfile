FROM wordpress:7.2.0-php8.4-apache

USER root

# GMP is required by WP-WebAuthn. Build the PHP extension against libgmp.
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgmp-dev \
    && docker-php-ext-install gmp \
    && apt-get purge -y --auto-remove libgmp-dev \
    && rm -rf /var/lib/apt/lists/*

# Fail the image build if GMP is not available in PHP.
RUN php -m | grep -qi '^gmp$'

LABEL org.opencontainers.image.source="https://github.com/simon-sebold/wordpress-customized"
