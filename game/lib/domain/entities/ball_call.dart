enum BallCall {
  strike,
  spare,
  gutter,
  miss,
  none;

  static BallCall ofMark(String mark, {bool inGutter = false}) =>
      switch (mark) {
        'X' => strike,
        '/' => spare,
        '-' => inGutter ? gutter : miss,
        _ => none,
      };
}
