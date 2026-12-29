# SQL Server

## راه‌اندازی

۱. رمزها و تنظیمات در فایل `.env` همین پوشه است. اگر می‌خواهید، قبل از اولین اجرا تغییرشان دهید.

۲. داخل همین پوشه اجرا کنید:

```
docker compose up -d
```

۳. وضعیت را ببینید: `docker compose ps` و برای خطا: `docker compose logs -f`

## قدم‌های بعدی

- اتصال از SSMS: سرور `localhost,1433`، کاربر `sa`، رمز `MSSQL_SA_PASSWORD`، گزینه Trust server certificate روشن.
- برای هر برنامه یک دیتابیس و Login جدا با دسترسی محدود بسازید. برنامه نباید با `sa` وصل شود.

## نگهداری و بکاپ

- وارد کانتینر شوید: `docker compose exec sqlserver bash` و سپس (نام دیتابیس را عوض کنید):

```
mkdir -p /var/opt/mssql/backup
/opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -Q "BACKUP DATABASE [MyDb] TO DISK='/var/opt/mssql/backup/MyDb.bak' WITH INIT, CHECKSUM"
```

- فایل را بیرون بیاورید: `docker compose cp sqlserver:/var/opt/mssql/backup/MyDb.bak .`
- هر چند وقت یک بار Restore را هم تست کنید.

## قبل از پروداکشن

- تک‌نود است. کلاستر (Always On) پیچیده است و لایسنس مناسب می‌خواهد.
- نسخه `Express` رایگان ولی محدود است. برای بار بیشتر `Standard` بخرید. نسخه `Developer` در پروداکشن مجاز نیست.
