# labees Development Guidelines

Auto-generated from all feature plans. Last updated: 2026-04-09

## Active Technologies
- Dart 3 (sdk: ^3.8.1) + flutter_bloc, freezed, retrofit 4.7.1, dio 5.9.0, dartz, get_it 9.2.0, json_serializable, infinite_scroll_pagination, image_picker (001-integrate-apis)
- SharedPreferences (auth token — already wired via DioClient interceptor) (001-integrate-apis)
- Dart 3 (sound null safety, `sdk: ^3.8.1`) + `flutter_bloc`, `freezed`, `retrofit 4.7.1`, `dio 5.9.0`, `dartz`, `get_it 9.2.0`, `json_serializable`, `infinite_scroll_pagination`, `image_picker` (002-api-alignment-v2)
- `shared_preferences` (auth token via `DioClient` interceptor) — unchanged (002-api-alignment-v2)

- [e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION] + [e.g., FastAPI, UIKit, LLVM or NEEDS CLARIFICATION] (001-integrate-apis)

## Project Structure

```text
backend/
frontend/
tests/
```

## Commands

cd src; pytest; ruff check .

## Code Style

[e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION]: Follow standard conventions

## Recent Changes
- 002-api-alignment-v2: Added Dart 3 (sound null safety, `sdk: ^3.8.1`) + `flutter_bloc`, `freezed`, `retrofit 4.7.1`, `dio 5.9.0`, `dartz`, `get_it 9.2.0`, `json_serializable`, `infinite_scroll_pagination`, `image_picker`
- 001-integrate-apis: Added Dart 3 (sdk: ^3.8.1) + flutter_bloc, freezed, retrofit 4.7.1, dio 5.9.0, dartz, get_it 9.2.0, json_serializable, infinite_scroll_pagination, image_picker

- 001-integrate-apis: Added [e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION] + [e.g., FastAPI, UIKit, LLVM or NEEDS CLARIFICATION]

<!-- MANUAL ADDITIONS START -->
<!-- MANUAL ADDITIONS END -->
