import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/note.dart';
import '../data/prefs.dart';
import '../data/repositories/note_repository.dart';

final prefsRepositoryProvider = Provider<PrefsRepository>((ref) {
  return PrefsRepository();
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository();
});

final darkModeProvider =
    AsyncNotifierProvider<DarkModeNotifier, bool>(DarkModeNotifier.new);

class DarkModeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return ref.watch(prefsRepositoryProvider).getDarkMode();
  }

  Future<void> toggle() async {
    final current = state.value ?? false;
    final next = !current;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(prefsRepositoryProvider).setDarkMode(next);
      return next;
    });
  }
}

final lastOpenedProvider = FutureProvider<String?>((ref) async {
  return ref.watch(prefsRepositoryProvider).getLastOpened();
});

final notesListProvider = FutureProvider<List<Note>>((ref) async {
  return ref.watch(noteRepositoryProvider).fetchNotes();
});

final dirtyCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(noteRepositoryProvider).countDirty();
});

final forceOfflineProvider =
    NotifierProvider<ForceOfflineNotifier, bool>(ForceOfflineNotifier.new);

class ForceOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOffline(bool value) {
    state = value;
  }
}

Future<int> syncNotes(WidgetRef ref) async {
  final repo = ref.read(noteRepositoryProvider);
  final dirtyCount = await repo.countDirty();
  if (dirtyCount == 0) return 0;

  await Future.delayed(const Duration(seconds: 1));
  await repo.markAllSync();

  ref.invalidate(notesListProvider);
  ref.invalidate(dirtyCountProvider);
  return dirtyCount;
}