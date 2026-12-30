import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تقدم الطالب محليًا: مفضلة، أخطائي، مجاب عنه — كما بميزات «طالب»
/// (MyFavoritesScreen / WrongAnswersScreen / MistakesTabScreen).
class ProgressState {
  const ProgressState({
    this.favorites = const {},
    this.mistakes = const {},
    this.answered = const {},
    this.branchKey,
  });

  final Set<int> favorites;
  final Set<int> mistakes;
  final Set<int> answered;
  final String? branchKey;

  ProgressState copyWith({
    Set<int>? favorites,
    Set<int>? mistakes,
    Set<int>? answered,
    String? branchKey,
  }) =>
      ProgressState(
        favorites: favorites ?? this.favorites,
        mistakes: mistakes ?? this.mistakes,
        answered: answered ?? this.answered,
        branchKey: branchKey ?? this.branchKey,
      );
}

class ProgressNotifier extends StateNotifier<ProgressState> {
  ProgressNotifier() : super(const ProgressState()) {
    _restore();
  }

  static const _favKey = 'favorites';
  static const _mistakeKey = 'mistakes';
  static const _answeredKey = 'answered';
  static const _branchKey = 'branch';

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    Set<int> read(String key) =>
        (prefs.getStringList(key) ?? []).map(int.parse).toSet();
    state = ProgressState(
      favorites: read(_favKey),
      mistakes: read(_mistakeKey),
      answered: read(_answeredKey),
      branchKey: prefs.getString(_branchKey),
    );
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _favKey, state.favorites.map((e) => '$e').toList());
    await prefs.setStringList(
        _mistakeKey, state.mistakes.map((e) => '$e').toList());
    await prefs.setStringList(
        _answeredKey, state.answered.map((e) => '$e').toList());
    if (state.branchKey != null) {
      await prefs.setString(_branchKey, state.branchKey!);
    }
  }

  void toggleFavorite(int questionId) {
    final next = {...state.favorites};
    next.contains(questionId) ? next.remove(questionId) : next.add(questionId);
    state = state.copyWith(favorites: next);
    _persist();
  }

  void recordAnswer(int questionId, {required bool correct}) {
    final answered = {...state.answered, questionId};
    final mistakes = {...state.mistakes};
    correct ? mistakes.remove(questionId) : mistakes.add(questionId);
    state = state.copyWith(answered: answered, mistakes: mistakes);
    _persist();
  }

  void setBranch(String key) {
    state = state.copyWith(branchKey: key);
    _persist();
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, ProgressState>(
        (_) => ProgressNotifier());
