using DictionaryApi.Application.Common;
using Microsoft.AspNetCore.Mvc;

namespace DictionaryApi.Api.Common;

public static class ResultExtensions
{
    /// <summary>Başarısız servis sonucunu ProblemDetails yanıtına çevirir.</summary>
    public static ObjectResult ToProblem(this ControllerBase controller, ServiceResult result) =>
        controller.Problem(
            statusCode: result.Status switch
            {
                ResultStatus.Invalid => StatusCodes.Status400BadRequest,
                ResultStatus.NotFound => StatusCodes.Status404NotFound,
                ResultStatus.Conflict => StatusCodes.Status409Conflict,
                ResultStatus.Unavailable => StatusCodes.Status503ServiceUnavailable,
                _ => StatusCodes.Status500InternalServerError,
            },
            title: result.Title,
            detail: result.Detail);
}
