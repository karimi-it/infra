using System.Diagnostics;
using System.Net.Http.Headers;
using System.Security.Cryptography;
using System.Text;
using Hangfire;
using Hangfire.Dashboard;
using Microsoft.Data.SqlClient;
using OpenTelemetry.Trace;

var builder = WebApplication.CreateBuilder(args);
var config = builder.Configuration;
string Required(string key) => !string.IsNullOrWhiteSpace(config[key])
    ? config[key]! : throw new InvalidOperationException($"Missing {key}.");

var connection = new SqlConnectionStringBuilder
{
    DataSource = "sqlserver,1433",
    InitialCatalog = "hangfire",
    UserID = "hangfire",
    Password = Required("HANGFIRE_DB_PASSWORD"),
    Encrypt = true,
    TrustServerCertificate = true // Local SQL Server with a self-signed certificate.
};
var access = new DashboardAccess(Required("HANGFIRE_DASHBOARD_USER"), Required("HANGFIRE_DASHBOARD_PASSWORD"));
var workers = config.GetValue<int>("HANGFIRE_WORKERS", 2);
if (workers < 1) throw new InvalidOperationException("HANGFIRE_WORKERS must be positive.");

builder.Services.AddHangfire(options => options
    .SetDataCompatibilityLevel(CompatibilityLevel.Version_180)
    .UseSimpleAssemblyNameTypeSerializer()
    .UseRecommendedSerializerSettings()
    .UseSqlServerStorage(connection.ConnectionString));
builder.Services.AddHangfireServer(options =>
{
    options.WorkerCount = workers;
    options.Queues = ["infra"];
});
builder.Services.AddOpenTelemetry().WithTracing(tracing =>
    tracing.AddSource(SampleJob.SourceName).AddOtlpExporter());

var app = builder.Build();
app.MapGet("/", () => Results.Redirect("/hangfire"));
app.UseHangfireDashboard("/hangfire", new DashboardOptions
{
    Authorization = [access],
    AppPath = null
});

var jobs = app.Services.GetRequiredService<IRecurringJobManager>();
const string jobId = "infra-heartbeat";
if (config.GetValue<bool>("HANGFIRE_DEMO_ENABLED"))
    jobs.AddOrUpdate<SampleJob>(jobId, "infra", job => job.Run(), Cron.Minutely());
else
    jobs.RemoveIfExists(jobId);

app.Run();

public sealed class SampleJob(ILogger<SampleJob> logger)
{
    public const string SourceName = "Infra.Jobs";
    private static readonly ActivitySource Source = new(SourceName);

    public void Run()
    {
        using var activity = Source.StartActivity("infra-heartbeat");
        logger.LogInformation("Hangfire heartbeat. TraceId={TraceId}", activity?.TraceId.ToString());
    }
}

// Local development only. Authenticate every dashboard request, including assets and POSTs.
sealed class DashboardAccess(string user, string password) : IDashboardAuthorizationFilter
{
    private readonly byte[] expected = Encoding.ASCII.GetBytes(
        Convert.ToBase64String(Encoding.UTF8.GetBytes($"{user}:{password}")));

    public bool Authorize(DashboardContext context)
    {
        var http = context.GetHttpContext();
        if (AuthenticationHeaderValue.TryParse(http.Request.Headers.Authorization, out var header)
            && header.Scheme.Equals("Basic", StringComparison.OrdinalIgnoreCase)
            && header.Parameter is not null
            && CryptographicOperations.FixedTimeEquals(Encoding.ASCII.GetBytes(header.Parameter), expected))
            return true;

        http.Response.Headers.WWWAuthenticate = "Basic realm=\"Hangfire\", charset=\"UTF-8\"";
        return false;
    }
}
