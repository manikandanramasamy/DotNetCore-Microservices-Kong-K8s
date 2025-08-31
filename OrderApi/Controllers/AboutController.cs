using System.Net;
using Asp.Versioning;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace OrderApi.Controllers
{

   // [ApiVersion(1, Deprecated = true)]
    [ApiVersion(2)]
    [ApiVersion(1)]
    [Route("api/v{v:apiVersion}/[controller]")]
    [ApiController]
 
    public class AboutController : ControllerBase
    {
        [HttpGet]
        [MapToApiVersion(1)]
        public IActionResult GetHostName()
        {
            return Ok($"This is Order Service - POD is ({Dns.GetHostName()})");
            
        }
        [HttpGet]
        [Route("GetHostName")]

        [MapToApiVersion(2)]
        public IActionResult GetHostNameV2()
        {
            return Ok($"This is Order Service v2 - POD is ({Dns.GetHostName()})");

        }
    }
}
