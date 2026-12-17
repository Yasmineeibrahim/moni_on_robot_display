import 'package:moni_on_robot_display/models/scan_output.dart';

enum ModelView { asBuilt, design, deviation }

enum ModelTool { layers, measure, laser }

class HomeState {
  static const int settingsIndex = 5;
  static const int cameraIndex = 6;

  final ModelView view;
  final ModelTool tool;

  final int navIndex;
  final ScanOutput? output;
  final bool loadingOutput;
  final String? modelPath;
  final double? modelProgress;

  const HomeState({
    this.view = ModelView.asBuilt,
    this.tool = ModelTool.measure,
    this.navIndex = 1,
    this.output,
    this.loadingOutput = false,
    this.modelPath,
    this.modelProgress,
  });

  HomeState copyWith({
    ModelView? view,
    ModelTool? tool,
    int? navIndex,
    ScanOutput? output,
    bool? loadingOutput,
    String? modelPath,
    double? modelProgress,
  }) {
    return HomeState(
      view: view ?? this.view,
      tool: tool ?? this.tool,
      navIndex: navIndex ?? this.navIndex,
      output: output ?? this.output,
      loadingOutput: loadingOutput ?? this.loadingOutput,
      modelPath: modelPath ?? this.modelPath,
      modelProgress: modelProgress ?? this.modelProgress,
    );
  }
}
