# Grafana (داشبورد)

## راه‌اندازی

۱. رمزها و تنظیمات در فایل `.env` همین پوشه است. اگر می‌خواهید، قبل از اولین اجرا تغییرشان دهید.

۲. داخل همین پوشه اجرا کنید:

```
docker compose up -d
```

۳. وضعیت را ببینید: `docker compose ps` و برای خطا: `docker compose logs -f`

## قدم‌های بعدی

- آدرس: `http://localhost:3000` با کاربر و رمز فایل `.env`
- منابع دادهٔ Prometheus، Loki و Tempo به‌صورت خودکار اضافه می‌شوند.
- لاگ‌ها: منوی Explore، منبع Loki، کوئری `{service="keycloak-1"}`
- متریک‌ها: منبع Prometheus، کوئری `up`
- در **Explore** با انتخاب **Tempo** عبارت `{ resource.service.name = "infra-hangfire" }` را جست‌وجو کنید. [نمونهٔ کامل](../tempo/README.md)

## نگهداری و بکاپ

- داشبوردها در volume به نام `infra_grafana_data` هستند. داشبوردهای مهم را به صورت JSON هم ذخیره کنید.

## قبل از پروداکشن

- برای ورود یکپارچه می‌توانید Grafana را به Keycloak وصل کنید.
