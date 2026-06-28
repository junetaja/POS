import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/table_item.dart';

final tableProvider = StateNotifierProvider<TableNotifier, List<TableItem>>(
  (ref) => TableNotifier(),
);

class TableNotifier extends StateNotifier<List<TableItem>> {
  TableNotifier()
    : super([
        TableItem(id: 1, status: 'Available', name: 'Table 1'),
        TableItem(id: 2, status: 'Available', name: 'Table 2'),
        TableItem(id: 3, status: 'Available', name: 'Table 3'),
        TableItem(id: 4, status: 'Available', name: 'Table 4'),
        TableItem(id: 5, status: 'Available', name: 'Table 5'),
        TableItem(id: 6, status: 'Available', name: 'Table 6'),
      ]);

  void updateTableStatus(int id, String newStatus) {
    final index = state.indexWhere((table) => table.id == id);
    if (index != -1) {
      final updatedTable = state[index].copyWith(status: newStatus);
      final updatedState = [...state];
      updatedState[index] = updatedTable;
      state = updatedState;
    }
  }

  void resetTables() {
    state = [
      TableItem(id: 1, status: 'Available', name: 'Table 1'),
      TableItem(id: 2, status: 'Available', name: 'Table 2'),
      TableItem(id: 3, status: 'Available', name: 'Table 3'),
      TableItem(id: 4, status: 'Available', name: 'Table 4'),
      TableItem(id: 5, status: 'Available', name: 'Table 5'),
      TableItem(id: 6, status: 'Available', name: 'Table 6'),
    ];
  }
}
