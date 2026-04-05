FROM php:8.0-apache

LABEL app="tcexam"
LABEL environment="production-root"

# ===============================
# SYSTEM & PHP EXTENSIONS
# ===============================
RUN apt-get update && apt-get install -y \
    wget \
    unzip \
    ca-certificates \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install \
    mysqli \
    pdo \
    pdo_mysql \
    gd \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# ===============================
# APACHE CONFIG
# ===============================
RUN a2enmod rewrite headers \
 && sed -i 's/ServerTokens OS/ServerTokens Prod/' /etc/apache2/conf-available/security.conf \
 && sed -i 's/ServerSignature On/ServerSignature Off/' /etc/apache2/conf-available/security.conf

# ===============================
# PHP CONFIG
# ===============================
RUN { \
    echo "expose_php=Off"; \
    echo "display_errors=Off"; \
    echo "display_startup_errors=Off"; \
    echo "log_errors=On"; \
    echo "memory_limit=256M"; \
    echo "upload_max_filesize=10M"; \
    echo "post_max_size=10M"; \
    echo "max_execution_time=120"; \
} > /usr/local/etc/php/conf.d/99-production.ini

# ===============================
# INSTALL TCEXAM
# ===============================
WORKDIR /var/www/html

# ENV TCEXAM_VERSION=16.3.7

RUN wget https://github.com/tecnickcom/tcexam/archive/refs/tags/${TCEXAM_VERSION}.zip \
 && unzip -q ${TCEXAM_VERSION}.zip \
 && cp -r tcexam-${TCEXAM_VERSION}/. . \
 && rm -rf tcexam-${TCEXAM_VERSION} ${TCEXAM_VERSION}.zip \
 && sed -i "s/define('K_DATABASE_USER_NAME', 'root');/define('K_DATABASE_USER_NAME', 'tcexam');/" /var/www/html/shared/config.default/tce_db_config.php \
 && mkdir -p /var/www/html/log /var/www/html/config \
 && chown -R www-data:www-data /var/www/html \
 && find /var/www/html -type d -exec chmod 755 {} \; \
 && find /var/www/html -type f -exec chmod 644 {} \; \
 && chmod -R 777 /var/www/html/cache /var/www/html/log /var/www/html/install \
 && chmod -R 777 /var/www/html/shared /var/www/html/admin /var/www/html/public

# Create entrypoint script to rename config directories on startup
RUN echo '#!/bin/bash\n\
set -e\n\
# Rename config.default to config only if config does not exist\n\
[ -d /var/www/html/shared/config.default ] && [ ! -d /var/www/html/shared/config ] && mv /var/www/html/shared/config.default /var/www/html/shared/config || true\n\
[ -d /var/www/html/admin/config.default ] && [ ! -d /var/www/html/admin/config ] && mv /var/www/html/admin/config.default /var/www/html/admin/config || true\n\
[ -d /var/www/html/public/config.default ] && [ ! -d /var/www/html/public/config ] && mv /var/www/html/public/config.default /var/www/html/public/config || true\n\
exec apache2-foreground' > /usr/local/bin/docker-entrypoint.sh \
 && chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 80

CMD ["/usr/local/bin/docker-entrypoint.sh"]
