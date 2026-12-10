namespace DictionaryApi.Application.Common;

public enum ResultStatus { Ok, Invalid, NotFound, Conflict, Unavailable }

/// <summary>Servis sonucu. API katmanı durumu HTTP koduna çevirir (400, 404, 409, 503).</summary>
public class ServiceResult
{
    protected ServiceResult(ResultStatus status, string? title, string? detail)
    {
        Status = status;
        Title = title;
        Detail = detail;
    }

    public ResultStatus Status { get; }
    public string? Title { get; }
    public string? Detail { get; }
    public bool IsSuccess => Status == ResultStatus.Ok;

    public static ServiceResult Success() => new(ResultStatus.Ok, null, null);

    public static ServiceResult Fail(ResultStatus status, string title, string? detail = null) => new(status, title, detail);
}

public sealed class ServiceResult<T> : ServiceResult
{
    private ServiceResult(ResultStatus status, T? value, string? title, string? detail) : base(status, title, detail) =>
        Value = value;

    public T? Value { get; }

    public static ServiceResult<T> Success(T value) => new(ResultStatus.Ok, value, null, null);

    public static new ServiceResult<T> Fail(ResultStatus status, string title, string? detail = null) =>
        new(status, default, title, detail);
}
