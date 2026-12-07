import 'package:flutter/foundation.dart';

/// What the user chose on the settings screen. Immutable: a change makes a
/// new object with [copyWith].
@immutable
class Settings {
  Settings({
    required this.darkMode,
    required this.pageSize,
    required List<String> nationalities,
  }) : nationalities = List.unmodifiable(nationalities);

  final bool darkMode;
  final int pageSize;

  /// Empty means all nationalities.
  final List<String> nationalities;

  Settings copyWith({
    bool? darkMode,
    int? pageSize,
    List<String>? nationalities,
  }) => Settings(
    darkMode: darkMode ?? this.darkMode,
    pageSize: pageSize ?? this.pageSize,
    nationalities: nationalities ?? this.nationalities,
  );

  /// True when the people list has to be fetched again.
  bool changesListOf(Settings other) =>
      pageSize != other.pageSize ||
      !listEquals(nationalities, other.nationalities);

  @override
  bool operator ==(Object other) =>
      other is Settings &&
      other.darkMode == darkMode &&
      other.pageSize == pageSize &&
      listEquals(other.nationalities, nationalities);

  @override
  int get hashCode =>
      Object.hash(darkMode, pageSize, Object.hashAll(nationalities));
}
