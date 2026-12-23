#!/bin/sh
set -e

# Hỗ trợ biến PORT động từ Render / Railway / Fly.io (mặc định 8080)
PORT="${PORT:-8080}"
sed -ri "s/Listen [0-9]+/Listen ${PORT}/" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:[0-9]+>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

# Tự động đợi DB cloud sẵn sàng và import 15 bảng + dữ liệu mẫu nếu bảng chưa tồn tại
if [ "${AUTO_MIGRATE:-true}" = "true" ]; then
    echo "[entrypoint] Kiểm tra kết nối database & chạy migrate tự động..."
    ATTEMPT=1
    MAX_ATTEMPTS=12
    until php /var/www/html/database/migrate.php; do
        if [ "$ATTEMPT" -ge "$MAX_ATTEMPTS" ]; then
            echo "[entrypoint] CẢNH BÁO: Không kết nối được DB sau ${MAX_ATTEMPTS} lần thử. Vẫn khởi động Apache."
            break
        fi
        echo "[entrypoint] Database chưa sẵn sàng (lần ${ATTEMPT}/${MAX_ATTEMPTS}), đợi 3s..."
        ATTEMPT=$((ATTEMPT + 1))
        sleep 3
    done
fi

echo "[entrypoint] Khởi động Apache trên cổng ${PORT}..."
exec apache2-foreground
