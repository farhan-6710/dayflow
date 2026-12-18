/// How one kind of item is saved through the API. Each call returns the item
/// as the server saved it.
abstract interface class ListService<T> {
  Future<T> create(T item);
  Future<T> update(T item);
  Future<void> delete(T item);
}
