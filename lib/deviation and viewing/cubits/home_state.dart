/// The three versions of the model the viewing bar switches between.
enum ModelView { asBuilt, design, deviation }

/// The tools in the side bar.
enum ModelTool { layers, measure, laser }

class HomeState {
  static const int settingsIndex = 5;
  static const int cameraIndex = 6;

  final ModelView view;
  final ModelTool tool;

  /// Selected item of the bottom bar (1 is the 3D model).
  final int navIndex;

  const HomeState({
    this.view = ModelView.asBuilt,
    this.tool = ModelTool.measure,
    this.navIndex = 1,
  });

  HomeState copyWith({ModelView? view, ModelTool? tool, int? navIndex}) {
    return HomeState(
      view: view ?? this.view,
      tool: tool ?? this.tool,
      navIndex: navIndex ?? this.navIndex,
    );
  }
}
