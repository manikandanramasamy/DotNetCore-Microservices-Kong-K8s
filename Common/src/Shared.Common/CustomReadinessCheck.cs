using Microsoft.Extensions.Diagnostics.HealthChecks;
using System.Threading;
using System.Threading.Tasks;

namespace Shared.Common
{
    public class CustomReadinessCheck : IHealthCheck
    {
        public Task<HealthCheckResult> CheckHealthAsync(
            HealthCheckContext context,
            CancellationToken cancellationToken = default)
        {
            // Add logic to check DB, external services, etc.
            bool isReady = CheckDatabaseConnection();

            if (isReady)
                return Task.FromResult(HealthCheckResult.Healthy("Ready"));
            else
                return Task.FromResult(HealthCheckResult.Unhealthy("Not Ready"));
        }

        private bool CheckDatabaseConnection()
        {
            // Simulate DB check
            return true; // or false if down
        }
    }

}


