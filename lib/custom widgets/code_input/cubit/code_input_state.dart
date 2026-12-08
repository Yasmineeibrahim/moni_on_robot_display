class CodeInputState {
  final String text;
  final int length;

  const CodeInputState({this.text = '', required this.length});

  /// The box that is currently being typed into.
  int get activeIndex => text.length.clamp(0, length - 1);

  /// The digit shown in box [index], or '' when it is still empty.
  String charAt(int index) => index < text.length ? text[index] : '';
}
