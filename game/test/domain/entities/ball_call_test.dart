import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/ball_call.dart';

void main() {
  test('names a ball from its mark', () {
    expect(BallCall.ofMark('X'), BallCall.strike);
    expect(BallCall.ofMark('/'), BallCall.spare);
    expect(BallCall.ofMark('-'), BallCall.gutter);
    expect(BallCall.ofMark('7'), BallCall.none);
  });
}
