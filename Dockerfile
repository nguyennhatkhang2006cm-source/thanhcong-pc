FROM php:8.2-apache

# Cài đặt extension PHP cần thiết cho MySQL, tiếng Việt mbstring, ảnh GD & nén zip
RUN apt-get update && apt-get install -y --no-install-recommends \
        libpng-dev \
        libjpeg-dev \
        libwebp-dev \
        libfreetype6-dev \
        libonig-dev \
        libzip-dev \
        ca-certificates \
        curl \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j$(nproc) pdo pdo_mysql mbstring gd zip opcache \
    && a2enmod rewrite headers expires deflate \
    && rm -rf /var/lib/apt/lists/*

# Cấu hình Apache trỏ thẳng DocumentRoot vào /var/www/html/public
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf \
    && printf '<Directory /var/www/html/public>\n\tAllowOverride All\n\tRequire all granted\n</Directory>\n' > /etc/apache2/conf-available/thanhcong.conf \
    && a2enconf thanhcong

# Thiết lập múi giờ hệ thống chuẩn Việt Nam (GMT+7)
ENV TZ=Asia/Ho_Chi_Minh
RUN ln -snf /usr/share/zoneinfo/Asia/Ho_Chi_Minh /etc/localtime && echo Asia/Ho_Chi_Minh > /etc/timezone

# Cấu hình PHP production an toàn & hỗ trợ upload ảnh 5MB+
RUN printf 'expose_php=Off\nupload_max_filesize=8M\npost_max_size=10M\nmemory_limit=256M\ndate.timezone=Asia/Ho_Chi_Minh\nsession.cookie_httponly=1\nsession.use_strict_mode=1\n' > /usr/local/etc/php/conf.d/thanhcong.ini

WORKDIR /var/www/html
COPY . /var/www/html
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh \
    && mkdir -p /var/www/html/public/uploads \
    && chown -R www-data:www-data /var/www/html/public/uploads

EXPOSE 8080
ENTRYPOINT ["docker-entrypoint.sh"]
