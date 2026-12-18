// Google reports a cancelled sign-in as "access_denied"
export function formatAuthErrorMessage(message) {
  return /access[_ ]denied/i.test(message) ? "Sign-in was cancelled." : message;
}
