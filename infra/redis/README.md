# Redis Cluster (سه Master)

## راه‌اندازی

۱. رمزها و تنظیمات در فایل `.env` همین پوشه است. اگر می‌خواهید، قبل از اولین اجرا تغییرشان دهید.

۲. داخل همین پوشه اجرا کنید:

```
docker compose up -d
```

۳. وضعیت را ببینید: `docker compose ps` و برای خطا: `docker compose logs -f`

## قدم‌های بعدی

- سرویس `redis-init` کلاستر را خودش می‌سازد. وضعیت `Exited (0)` برای آن طبیعی است.
- بررسی: `docker compose exec redis-1 sh` و بعد داخل کانتینر:

```
REDISCLI_AUTH=$REDIS_PASSWORD redis-cli -c -p 7001 cluster info
```

- باید `cluster_state:ok` ببینید.
- برای اتصال برنامه‌ای که روی ویندوز اجرا می‌شود (نه داخل Docker)، خط `redis-1 تا redis-3` را به فایل hosts اضافه کنید (راهنمای اصلی را ببینید).
- رشته اتصال در .NET:

```
redis-1:7001,redis-2:7002,redis-3:7003,password=YOUR_PASSWORD
```

## نگهداری و بکاپ

- داده هر نود در volume جدا ذخیره می‌شود (AOF).
- **این کلاستر Replica ندارد.** اگر یکی از نودها خاموش شود، کل کلاستر تا برگشتن آن از کار می‌افتد. داده فقط بین سه نود تقسیم می‌شود.
- اگر قبلاً نسخه ۶ نودی را اجرا کرده‌اید، قبل از اجرا داده قدیمی Redis را حذف کنید (همه داده Redis پاک می‌شود):

```
docker rm -f infra-redis-1-1 infra-redis-2-1 infra-redis-3-1 infra-redis-4-1 infra-redis-5-1 infra-redis-6-1 infra-redis-init-1
docker volume rm infra_redis1_data infra_redis2_data infra_redis3_data infra_redis4_data infra_redis5_data infra_redis6_data
```

- سرویس `redis-exporter` فقط متریک نود `redis-1` را می‌دهد.

## قبل از پروداکشن

- مقدار `REDIS_MAXMEMORY` را متناسب با مصرف تنظیم کنید.
- پورت‌های Redis را هرگز به اینترنت باز نکنید.
