import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.read(databaseProvider));
});

final userProvider = AsyncNotifierProvider<UserNotifier, User?>(
  UserNotifier.new,
);

class UserNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    return null;
  }

  Future<void> login({required String userName, required String pass}) async {
    state = const AsyncValue.loading();
    try {
      final repos = ref.read(userRepositoryProvider);
      final user = await repos.loginDB(userName, pass);
      state = AsyncValue.data(user);
      print('AUTH USER == > $user');
    } catch (err, stackTrace) {
      print("ERRORR LOGIN ==> $err");
      print("ERRORR 2 LOGIN ==> $stackTrace");
    }
  }
}

final userIdProvider = StateProvider<int>((ref) => 0);
