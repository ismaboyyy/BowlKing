import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/domain/repositories/haptics_repository.dart';

void playTapFeedback(BuildContext context) {
  unawaited(context.read<HapticsRepository>().tap());
}
