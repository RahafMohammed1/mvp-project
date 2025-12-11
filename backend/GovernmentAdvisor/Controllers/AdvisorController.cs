using Microsoft.AspNetCore.Mvc;
using GovernmentAdvisor.Services;

namespace GovernmentAdvisor.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AdvisorController : ControllerBase
    {
        // Endpoint لاستفسارات المواطنين عن الخدمات أو حالة وثائق فردية
        [HttpPost("ask")]
        public IActionResult Ask([FromBody] QuestionModel model)
        {
            if (model == null || string.IsNullOrWhiteSpace(model.Question))
                return BadRequest(new { error = "question required" });

            string serviceType = ServiceClassifier.GetService(model.Question);
            string prologJson;

            // ----------------- استعلام حالة وثيقة واحدة -----------------
            if (serviceType == "info_passport" || serviceType == "info_national_id" || serviceType == "info_driving_license")
            {
                string doc = serviceType.Replace("info_", ""); 
                prologJson = PrologEngine.RunServiceInfo(doc); 
            }

            // ----------------- استعلام جميع الوثائق المنتهية -----------------
            else if (serviceType == "info_expired")
            {
                prologJson = PrologEngine.RunServiceInfo("expired");

            }
            // ----------------- خدمات أخرى -----------------
            else
            {
                prologJson = PrologEngine.RunService(serviceType);
            }

            return Content(prologJson, "application/json");
        }

        // Endpoint لاستعلام الحالة الحالية لوثائق معينة (يمكن الاستغناء عنه إذا تريد كل الاستعلام من /ask)
        [HttpGet("info/{document}")]
        public IActionResult Info(string document)
        {
            if (string.IsNullOrWhiteSpace(document))
                return BadRequest(new { error = "document required" });

            string prologJson = PrologEngine.RunServiceInfo(document.ToLower());
            return Content(prologJson, "application/json");
        }

        // Endpoint لاستعلام جميع الوثائق المنتهية
        [HttpGet("info/expired")]
        public IActionResult ExpiredDocuments()
        {
            string prologJson = PrologEngine.RunServiceInfo("expired");
            return Content(prologJson, "application/json");
        }
    }

    // نموذج السؤال
    public class QuestionModel
    {
        public string Question { get; set; }
    }
}
