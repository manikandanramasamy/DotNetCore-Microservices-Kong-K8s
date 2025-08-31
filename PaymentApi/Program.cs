using Microsoft.AspNetCore.Diagnostics.HealthChecks;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container.

builder.Services.AddControllers();
// Learn more about configuring Swagger/OpenAPI at https://aka.ms/aspnetcore/swashbuckle
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddHealthChecks()
    .AddCheck<CustomReadinessCheck>("readiness");

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseAuthorization();

app.MapControllers();

// Liveness - is the app running?
app.MapHealthChecks("/healthz");

// Readiness - is the app ready to serve traffic?
app.MapHealthChecks("/ready", new HealthCheckOptions
{
    Predicate = (check) => check.Name == "readiness"
});

//Graceful Shutdown Handling
app.Lifetime.ApplicationStopping.Register(() =>
{
    // Cleanup logic like closing connections
});

app.Run();
