import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/scanning/models/scan_mode.dart';

class ScanOptionsCubit extends Cubit<ScanMode> {
  ScanOptionsCubit() : super(ScanMode.specificArea);

  bool select(ScanMode mode) {
    if (state == mode) return true;
    emit(mode);
    return false;
  }
}
