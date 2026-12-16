class CodeInputState {
  final String text;
  final int length;

  const CodeInputState({this.text = '', required this.length});

  int get activeIndex => text.length.clamp(0, length - 1);

  String charAt(int index) => index < text.length ? text[index] : '';
}
