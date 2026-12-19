/// A new list with the item at [from] moved to [to].
List<T> moveItem<T>(List<T> items, int from, int to) {
  final rest = [...items]..removeAt(from);
  return [...rest.take(to), items[from], ...rest.skip(to)];
}
