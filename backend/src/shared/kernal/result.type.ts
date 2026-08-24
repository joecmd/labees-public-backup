export class Result<T> {
  public readonly isSuccess: boolean;
  public readonly isFailure: boolean;
  public readonly error: string | null;
  public readonly statusCode?: number;
  public readonly details?: unknown;
  private readonly _value: T | undefined;

  private constructor(
    isSuccess: boolean,
    error?: string | null,
    value?: T,
    statusCode?: number,
    details?: unknown
  ) {
    if (isSuccess && error) {
      throw new Error(
        'InvalidOperation: A result cannot be successful and contain an error'
      );
    }
    if (!isSuccess && !error) {
      throw new Error(
        'InvalidOperation: A failing result needs to contain an error message'
      );
    }

    this.isSuccess = isSuccess;
    this.isFailure = !isSuccess;
    this.error = error ?? null;
    this._value = value;
    this.statusCode = statusCode;
    this.details = details;
  }

  public getValue(): T {
    if (!this.isSuccess || this._value === undefined) {
      throw new Error(
        "Can't get the value of an error result. Use 'errorValue' instead."
      );
    }
    return this._value;
  }

  public errorValue(): string | null {
    return this.error;
  }

  public static ok<U>(value?: U): Result<U> {
    return new Result<U>(true, null, value);
  }

  public static fail<U>(
    error: string,
    statusCode: number = 400,
    details?: unknown
  ): Result<U> {
    return new Result<U>(false, error, undefined, statusCode, details);
  }
}
