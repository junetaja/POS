class TableItem {
  final String name;
  final String status;
  final int id;

  TableItem({required this.name, required this.status, required this.id});

  TableItem copyWith({String? name, String? status, int? id}) {
    return TableItem(
      name: name ?? this.name,
      status: status ?? this.status,
      id: id ?? this.id,
    );
  }
}
