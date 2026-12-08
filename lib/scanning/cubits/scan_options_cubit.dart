import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';

/// The scan option that is currently selected.
class ScanOptionsCubit extends Cubit<ScanMode> {
  ScanOptionsCubit() : super(ScanMode.specificArea);

  /// Tapping an option selects it; tapping the selected one again means
  /// "continue". Returns true in that second case.
  bool select(ScanMode mode) {
    if (state == mode) return true;
    emit(mode);
    return false;
  }
}
