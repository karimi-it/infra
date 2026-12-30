# Kafka (سه نود KRaft) و Kafka UI

## راه‌اندازی

۱. داخل همین پوشه:

```
docker compose up -d
```

۲. چند دقیقه صبر کنید و وضعیت را ببینید: `docker compose ps`

۳. پنل وب: `http://localhost:8085` با کاربر و رمز فایل `.env`

## ساخت Topic

ساخت خودکار Topic خاموش است. از پنل وب بسازید، یا:

```
docker compose exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:19092 --create --topic orders --partitions 3 --replication-factor 3
```

## اتصال برنامه

- برنامه روی ویندوز: `localhost:9092,localhost:9094,localhost:9096`
- برنامه داخل Docker: `kafka-1:19092,kafka-2:19092,kafka-3:19092`

## نکته‌ها

- با خاموش شدن یک نود کار ادامه دارد. با دو نود خاموش، نوشتن متوقف می‌شود.
- پیام‌ها ۷ روز نگه داشته می‌شوند.
- `KAFKA_CLUSTER_ID` را بعد از اولین اجرا تغییر ندهید.

## قبل از پروداکشن

- ارتباط **بدون رمز و TLS** است. قبل از باز کردن روی شبکه، SASL و TLS را فعال کنید.
- آدرس `localhost` در تنظیمات `EXTERNAL` را به نام واقعی سرور تغییر دهید.
- نسخه `kafka-ui` را از `latest` به یک نسخه مشخص تغییر دهید.
