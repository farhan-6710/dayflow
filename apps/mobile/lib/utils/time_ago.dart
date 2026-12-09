/// "just now", "5 min ago", "2 hours ago", "3 days ago".
String timeAgo(DateTime time, DateTime now) {
  final gap = now.difference(time);
  if (gap.inMinutes < 1) return 'just now';
  if (gap.inHours < 1) return '${gap.inMinutes} min ago';
  if (gap.inDays < 1) {
    return gap.inHours == 1 ? '1 hour ago' : '${gap.inHours} hours ago';
  }
  return gap.inDays == 1 ? '1 day ago' : '${gap.inDays} days ago';
}
