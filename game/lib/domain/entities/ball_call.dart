enum BallCall {
  strike,
  spare,
  gutter,
  none;

  static BallCall ofMark(String mark) => switch (mark) {
    'X' => strike,
    '/' => spare,
    '-' => gutter,
    _ => none,
  };
}
