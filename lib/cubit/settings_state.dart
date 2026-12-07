import 'package:flutter/foundation.dart';

@immutable
class Settings {
  Settings({
    required this.darkMode,
    required this.pageSize,
    required List<String> nationalities,
  }) : nationalities = List.unmodifiable(nationalities);

  final bool darkMode;
  final int pageSize;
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

  bool affectsList(Settings other) =>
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
