import 'package:equatable/equatable.dart';

sealed class AudioState extends Equatable {
  const AudioState();

  @override
  List<Object> get props => [];
}

class AudioIdle extends AudioState {
  const AudioIdle();
}

class AudioJingle extends AudioState {
  const AudioJingle();
}

class AudioMusic extends AudioState {
  const AudioMusic();
}
