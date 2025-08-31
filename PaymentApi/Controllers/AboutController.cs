using System.Net;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace PaymentApi.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AboutController : ControllerBase
    {
        [HttpGet]
        public string GetHostName()
        {
            return $"This is Payment Service - POD is ({Dns.GetHostName()})";
        }
    }
}
