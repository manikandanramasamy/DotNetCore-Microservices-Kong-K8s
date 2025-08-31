using Asp.Versioning;
using Asp.Versioning.Builder;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.Extensions.Options;
using Microsoft.OpenApi.Models;

var builder = WebApplication.CreateBuilder(args);


builder.Services.AddControllers();  // Required for controllers

#region API Versioning Configuration
builder.Services.AddApiVersioning(options =>
{
    options.DefaultApiVersion = new ApiVersion(1,0);
    options.AssumeDefaultVersionWhenUnspecified = true;
    options.ReportApiVersions=true;
    options.ApiVersionReader = ApiVersionReader.Combine(
         new UrlSegmentApiVersionReader(),
         new HeaderApiVersionReader("X-Api-Version"));
})
.AddApiExplorer(options =>
{
    options.GroupNameFormat = "'v'V";
    options.SubstituteApiVersionInUrl = true;
}); ;
#endregion

#region Swagger Configuration
builder.Services.AddSwaggerGen((options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Version = "Version 1",
        Title = "OrderApi V1",
        Description = "An ASP.NET Core Web API for testing versioning"
    });

    options.SwaggerDoc("v2", new OpenApiInfo
    {
        Version = "Version 2",
        Title = "OrderApi V2",
        Description = "An ASP.NET Core Web API for testing versioning"
    });
}));
#endregion

builder.Services.AddHealthChecks()
    .AddCheck<CustomReadinessCheck>("readiness");
var app = builder.Build();
#region Swagger UI Configuration
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(options =>
    {
        var descriptions = app.DescribeApiVersions();

        foreach (var description in descriptions)
        {
            var url = $"/swagger/{description.GroupName}/swagger.json";
            var name = description.GroupName.ToUpperInvariant();

            options.SwaggerEndpoint(url, name);
        }
    });
}
#endregion
// Liveness - is the app running?
app.MapHealthChecks("/healthz");
// Readiness - is the app ready to serve traffic?
app.MapHealthChecks("/ready", new HealthCheckOptions
{
    Predicate = (check) => check.Name == "readiness"
});

//TODO : Authorization
//app.UseAuthorization();

app.MapControllers(); // Required for controllers


//Graceful Shutdown Handling
app.Lifetime.ApplicationStopping.Register(() =>
{
    // Cleanup logic like closing connections
});

app.Run();
