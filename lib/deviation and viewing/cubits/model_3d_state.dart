/// The three versions of the model the viewing bar switches between.
enum ModelView { asBuilt, design, deviation }

/// The tools in the side bar.
enum ModelTool { layers, measure }

class Model3dState {
  final ModelView view;
  final ModelTool tool;

  /// Selected item of the bottom bar (1 is the 3D model).
  final int navIndex;

  const Model3dState({
    this.view = ModelView.asBuilt,
    this.tool = ModelTool.measure,
    this.navIndex = 1,
  });

  Model3dState copyWith({ModelView? view, ModelTool? tool, int? navIndex}) {
    return Model3dState(
      view: view ?? this.view,
      tool: tool ?? this.tool,
      navIndex: navIndex ?? this.navIndex,
    );
  }
}
