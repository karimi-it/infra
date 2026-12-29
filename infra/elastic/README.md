# Elasticsearch و Kibana

## راه‌اندازی

۱. رمزها و تنظیمات در فایل `.env` همین پوشه است. اگر می‌خواهید، قبل از اولین اجرا تغییرشان دهید.

۲. داخل همین پوشه اجرا کنید:

```
docker compose up -d
```

۳. وضعیت را ببینید: `docker compose ps` و برای خطا: `docker compose logs -f`

## قدم‌های بعدی

- روی ویندوز اول این دستور را بزنید (بعد از هر ری‌استارت WSL دوباره لازم است):

```
wsl -d docker-desktop sysctl -w vm.max_map_count=1048576
```

- آدرس Kibana: `http://localhost:5601` (یا از طریق Nginx: `https://kibana.infra.local`)
- کاربر: `elastic` و رمز: مقدار `ELASTIC_PASSWORD` در فایل `.env`
- بررسی کلاستر: در Kibana بخش Dev Tools دستور `GET _cluster/health` را بزنید. وضعیت باید `green` باشد و تعداد node برابر ۳.
- برنامه‌ها به `https://localhost:9200` وصل می‌شوند. فایل CA را این‌طور بردارید: `docker compose cp es01:/usr/share/elasticsearch/config/certs/ca/ca.crt .`
- برای برنامه‌ها کاربر `elastic` را استفاده نکنید. برای هر برنامه کاربر یا API Key محدود بسازید.

## نگهداری و بکاپ

- داده در volumeهای `infra_es0*_data` است. کپی مستقیم volume بکاپ معتبر نیست. از **Snapshot and Restore** در Kibana استفاده کنید (مثلاً روی مخزن S3).
- برای حذف خودکار داده قدیمی، **Index Lifecycle Policy** تعریف کنید.

## قبل از پروداکشن

- بعد از تشکیل کلاستر، خط `cluster.initial_master_nodes` را از هر سه سرویس حذف کنید.
- حافظه Heap (مقدار `ES_JAVA_HEAP`) حدود نصف `ES_MEM_LIMIT` باشد.
