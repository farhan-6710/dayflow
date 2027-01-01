// Emails are the same whatever their capitals, and spaces around them do not count
export function isSameEmail(first, second) {
  return first.trim().toLowerCase() === second.trim().toLowerCase();
}
