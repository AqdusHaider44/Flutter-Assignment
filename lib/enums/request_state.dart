/// Enum representing the lifecycle state of an async API request.
/// Used by [CourseController] so screens can render the correct UI
/// (loading spinner, error message, or data) without embedding
/// request/response logic directly in the widget tree.
enum RequestState {
  idle,
  loading,
  success,
  error,
}
