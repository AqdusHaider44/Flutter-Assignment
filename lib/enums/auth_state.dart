/// Enum representing the various states of authentication throughout
/// the app lifecycle. Used by [AuthController] to notify listeners
/// (screens) so the UI can react appropriately (e.g. show a loader,
/// show an error, or navigate on success).
enum AuthState {
  unauthenticated,
  authenticating,
  authenticated,
  registering,
  registrationSuccess,
  error,
}
