unit ClientApp.Result;

interface

uses
  System.SysUtils;

type
  // A generic record to encapsulate the result of an operation.
  // which can be a success (with a value) or a failure (with an exception).
  TResult<T> = record
  private
    FValue: T;
    FError: Exception;
  public
    function IsSuccess: Boolean;

    property Value: T read FValue;
    property Error: Exception read FError;

    class function Success(const Value: T): TResult<T>; static;
    class function Failure(const Error: Exception): TResult<T>; static;
  end;

implementation

{ TResult<T> }

class function TResult<T>.Success(const Value: T): TResult<T>;
begin
  Result.FValue := Value;
  Result.FError := nil;
end;

class function TResult<T>.Failure(const Error: Exception): TResult<T>;
begin
  Result.FValue := Default(T);
  Result.FError := Error;
end;

function TResult<T>.IsSuccess: Boolean;
begin
  Result := (FError = nil) and (FValue <> Default(T));
end;

end.
