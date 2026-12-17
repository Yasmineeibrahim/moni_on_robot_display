import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/deviation and viewing/services/scan_output_service.dart';
import 'package:moni_on_robot_display/models/scan_output.dart';
import 'package:moni_on_robot_display/deviation and viewing/cubits/home_state.dart';
import 'package:moni_on_robot_display/scanning/services/robot_service.dart';
import 'package:moni_on_robot_display/services/robot_address_store.dart';

class HomeCubit extends Cubit<HomeState> {
  final RobotAddressStore _store;
  Timer? _poll;

  HomeCubit({RobotAddressStore? store})
      : _store = store ?? RobotAddressStore(),
        super(const HomeState());

  Future<String> robotUrl() async =>
      await _store.load() ?? RobotService.defaultBaseUrl;

  void showView(ModelView view) => emit(state.copyWith(view: view));

  void selectTool(ModelTool tool) => emit(state.copyWith(tool: tool));

  void selectNav(int index) {
    emit(state.copyWith(navIndex: index));
    if (index <= 1 && state.output == null) loadOutput();
  }

  Future<void> loadOutput() async {
    if (state.loadingOutput) return;
    emit(state.copyWith(loadingOutput: true));
    ScanOutput? output;
    try {
      final String url = await robotUrl();
      output = await ScanOutputService(RobotService(baseUrl: url)).load();
    } catch (_) {
      output = null;
    }
    if (isClosed) return;
    emit(state.copyWith(output: output, loadingOutput: false));
    await _downloadModel();
    _watchExtras();
  }

  void _watchExtras() {
    _poll?.cancel();
    final ScanOutput? output = state.output;
    if (output == null || (output.plan != null && output.modelUrl != null)) {
      return;
    }
    _poll = Timer.periodic(const Duration(seconds: 15), (_) async {
      final ScanOutput? current = state.output;
      if (current == null) return;
      final String url = await robotUrl();
      final ScanOutput updated =
          await ScanOutputService(RobotService(baseUrl: url))
              .refreshExtras(current);
      if (isClosed) return;
      emit(state.copyWith(output: updated));
      await _downloadModel();
      if (updated.plan != null && updated.modelUrl != null) _poll?.cancel();
    });
  }

  Future<void> _downloadModel() async {
    final String? url = state.output?.modelUrl;
    if (url == null || state.modelPath != null) return;
    final File file = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}moni_scan_model.glb',
    );
    final String base = await robotUrl();
    final bool saved = await RobotService(baseUrl: base).downloadTo(url, file);
    if (saved && !isClosed) emit(state.copyWith(modelPath: file.path));
  }

  @override
  Future<void> close() {
    _poll?.cancel();
    return super.close();
  }
}
