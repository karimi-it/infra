# جمع‌آوری OpenTelemetry و لاگ‌های Docker با Alloy

داخل همین پوشه یا در ریشهٔ مجموعه اجرا کنید.

```sh
docker compose up -d
```

وضعیت را در [پنل Alloy](http://localhost:12345) ببینید. Alloy در این مجموعه نقش OpenTelemetry Collector را دارد. سرویس دیگری روی پورت‌های ورودی اجرا نکنید.

| نوع داده | مقصد داخلی | محل مشاهده |
| --- | --- | --- |
| لاگ کانتینرها و لاگ ارسالی برنامه | Loki | Grafana، منبع Loki |
| متریک برنامه | Prometheus | Grafana، منبع Prometheus |
| مسیر اجرای درخواست یا Job | Tempo | Grafana، منبع Tempo |

هر مقصد باید در حال اجرا باشد. برای نمونهٔ آماده، [راهنمای تست با Hangfire](../tempo/README.md) را ببینید. پس از تغییر فایل `config.alloy` روی نصب قبلی، سرویس را با `docker compose restart alloy` بازنشانی کنید.

## اتصال برنامهٔ دات‌نت

برای یک ASP.NET Core API که هنوز ابزار رهگیری ندارد، این بسته‌ها را به پروژه اضافه کنید.

```sh
dotnet add package OpenTelemetry.Extensions.Hosting
dotnet add package OpenTelemetry.Instrumentation.AspNetCore
dotnet add package OpenTelemetry.Instrumentation.Http
dotnet add package OpenTelemetry.Exporter.OpenTelemetryProtocol
```

قبل از `builder.Build()` رهگیری درخواست‌های ورودی و خروجی را فعال کنید.

```csharp
using OpenTelemetry.Trace;

builder.Services.AddOpenTelemetry()
    .WithTracing(t => t
        .AddAspNetCoreInstrumentation()
        .AddHttpClientInstrumentation()
        .AddOtlpExporter());
```

متغیرهای زیر را روی **خود برنامه** تنظیم کنید و برای هر سرویس نام متفاوتی بدهید. برای برنامه‌ای که روی میزبان اجرا می‌شود از این مقادیر استفاده کنید.

```dotenv
OTEL_SERVICE_NAME=wallet-api
OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317
OTEL_EXPORTER_OTLP_PROTOCOL=grpc
```

- در کانتینر عضو شبکهٔ `infra` نشانی مقصد را `http://alloy:4317` بگذارید.
- برای HTTP به‌جای gRPC، پروتکل را `http/protobuf` و پورت را `4318` بگذارید. در متغیر عمومی مقصد نیازی به افزودن `/v1/traces` نیست.
- کد بالا فقط Trace تولید می‌کند. برای ارسال متریک یا لاگ با OTLP، تنظیمات مربوط به هرکدام را هم در برنامه فعال کنید. خروجی استاندارد کانتینرها جداگانه جمع‌آوری می‌شود. ارسال دوبارهٔ یک لاگ از هر دو مسیر می‌تواند آن را تکراری کند.
- پورت‌های سمت میزبان و نشانی داخلی Tempo از فایل `.env` خوانده می‌شوند. دسترسی Alloy به `docker.sock` حساس است. ورودی‌ها و پنل آن را عمومی نکنید.
