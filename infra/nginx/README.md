# Nginx (ورودی HTTPS)

## راه‌اندازی

۱. رمزها و تنظیمات در فایل `.env` همین پوشه است. اگر می‌خواهید، قبل از اولین اجرا تغییرشان دهید.

۲. داخل همین پوشه اجرا کنید:

```
docker compose up -d
```

۳. وضعیت را ببینید: `docker compose ps` و برای خطا: `docker compose logs -f`

## قدم‌های بعدی

- آدرس‌ها: `auth`، `kibana`، `grafana`، `vault`، `s3`، `minio` با پسوند `.infra.local`
- این نام‌ها را به فایل hosts اضافه کنید (راهنمای اصلی).
- گواهی خودامضاست و مرورگر هشدار می‌دهد. برای اعتماد به آن:

```
docker compose cp nginx:/etc/nginx/certs/infra.crt .
```

- سپس فایل را در ویندوز در **Trusted Root Certification Authorities** وارد کنید.

## نگهداری و بکاپ

- تنظیمات در `conf.d/infra.conf` است. بعد از تغییر:

```
docker compose exec nginx nginx -t
docker compose exec nginx nginx -s reload
```

## قبل از پروداکشن

- گواهی معتبر (Let's Encrypt یا گواهی سازمان) و دامنه واقعی بگذارید.
- برای دسترسی از شبکه، `NGINX_BIND_IP` را تغییر دهید و با Firewall محدود کنید. پنل‌های مدیریتی را عمومی نکنید.
