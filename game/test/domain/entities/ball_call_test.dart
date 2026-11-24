import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/ball_call.dart';

void main() {
  test('names a ball from its mark', () {
    expect(BallCall.ofMark('X'), BallCall.strike);
    expect(BallCall.ofMark('/'), BallCall.spare);
    expect(BallCall.ofMark('-'), BallCall.miss);
    expect(BallCall.ofMark('7'), BallCall.none);
  });

  test('a ball without a pin is a gutter only when it fell in the gutter', () {
    expect(BallCall.ofMark('-', inGutter: true), BallCall.gutter);
    expect(BallCall.ofMark('-', inGutter: false), BallCall.miss);
    expect(BallCall.ofMark('X', inGutter: true), BallCall.strike);
  });
}
