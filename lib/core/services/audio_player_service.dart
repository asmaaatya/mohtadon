import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class AudioTrack extends Equatable {
  const AudioTrack({
    required this.title,
    required this.subtitle,
    required this.url,
    this.localPath,
    this.isLiveStream = false,
  });

  final String title;
  final String subtitle;
  final String url;
  final String? localPath;
  final bool isLiveStream;

  bool get isOffline => localPath != null && localPath!.isNotEmpty;

  @override
  List<Object?> get props => [title, subtitle, url, localPath, isLiveStream];
}

class AppAudioState extends Equatable {
  const AppAudioState({
    this.playlist = const [],
    this.currentIndex = 0,
    this.isPlaying = false,
    this.isBuffering = false,
    this.isShuffleEnabled = false,
    this.isRepeatOne = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
  });

  final List<AudioTrack> playlist;
  final int currentIndex;
  final bool isPlaying;
  final bool isBuffering;
  final bool isShuffleEnabled;
  final bool isRepeatOne;
  final Duration position;
  final Duration duration;
  final String? errorMessage;

  AudioTrack? get currentTrack =>
      playlist.isNotEmpty && currentIndex >= 0 && currentIndex < playlist.length
      ? playlist[currentIndex]
      : null;

  bool get hasTrack => currentTrack != null;

  AppAudioState copyWith({
    List<AudioTrack>? playlist,
    int? currentIndex,
    bool? isPlaying,
    bool? isBuffering,
    bool? isShuffleEnabled,
    bool? isRepeatOne,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AppAudioState(
      playlist: playlist ?? this.playlist,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      isShuffleEnabled: isShuffleEnabled ?? this.isShuffleEnabled,
      isRepeatOne: isRepeatOne ?? this.isRepeatOne,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    playlist,
    currentIndex,
    isPlaying,
    isBuffering,
    isShuffleEnabled,
    isRepeatOne,
    position,
    duration,
    errorMessage,
  ];
}

class AudioPlayerService {
  AudioPlayerService() {
    _subscriptions = [
      _player.playerStateStream.listen((playerState) {
        final processing = playerState.processingState;
        final buffering =
            processing == ProcessingState.loading ||
            processing == ProcessingState.buffering;

        state.value = state.value.copyWith(
          isPlaying: playerState.playing,
          isBuffering: buffering,
        );

        if (processing == ProcessingState.completed) {
          if (state.value.isRepeatOne) {
            unawaited(_player.seek(Duration.zero));
            unawaited(_player.play());
          } else if (state.value.playlist.length > 1) {
            unawaited(next());
          }
        }
      }),
      _player.positionStream.listen((pos) {
        state.value = state.value.copyWith(position: pos);
      }),
      _player.durationStream.listen((dur) {
        state.value = state.value.copyWith(duration: dur ?? Duration.zero);
      }),
      _player.currentIndexStream.listen((idx) {
        if (idx != null && idx < state.value.playlist.length) {
          state.value = state.value.copyWith(currentIndex: idx);
        }
      }),
    ];
  }

  final AudioPlayer _player = AudioPlayer();
  final ValueNotifier<AppAudioState> state = ValueNotifier(
    const AppAudioState(),
  );
  late final List<StreamSubscription<dynamic>> _subscriptions;

  Future<void> playPlaylist(
    List<AudioTrack> tracks, {
    int initialIndex = 0,
  }) async {
    if (tracks.isEmpty) return;
    final safeIndex = initialIndex.clamp(0, tracks.length - 1);

    state.value = state.value.copyWith(
      playlist: tracks,
      currentIndex: safeIndex,
      isBuffering: true,
      position: Duration.zero,
      duration: Duration.zero,
      clearError: true,
    );

    try {
      final sources = tracks
          .map(
            (t) => t.isOffline
                ? AudioSource.file(t.localPath!)
                : AudioSource.uri(Uri.parse(t.url)),
          )
          .toList();
      await _player.setAudioSources(sources, initialIndex: safeIndex);
      await _player.setShuffleModeEnabled(state.value.isShuffleEnabled);
      await _player.setLoopMode(
        state.value.isRepeatOne ? LoopMode.one : LoopMode.off,
      );
      await _player.play();
    } catch (e) {
      state.value = state.value.copyWith(
        isBuffering: false,
        isPlaying: false,
        errorMessage: 'تعذر تشغيل الملف الصوتي. تأكد من الاتصال بالإنترنت.',
      );
    }
  }

  Future<void> playSingleTrack(AudioTrack track) async {
    await playPlaylist([track], initialIndex: 0);
  }

  Future<void> togglePlayPause() async {
    if (!state.value.hasTrack) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> next() async {
    if (_player.hasNext) {
      await _player.seekToNext();
    } else if (state.value.playlist.isNotEmpty) {
      final nextIndex =
          (state.value.currentIndex + 1) % state.value.playlist.length;
      await jumpToIndex(nextIndex);
    }
  }

  Future<void> previous() async {
    if (_player.hasPrevious) {
      await _player.seekToPrevious();
    } else if (state.value.playlist.isNotEmpty) {
      final prevIndex =
          (state.value.currentIndex - 1 + state.value.playlist.length) %
          state.value.playlist.length;
      await jumpToIndex(prevIndex);
    }
  }

  Future<void> jumpToIndex(int index) async {
    if (index < 0 || index >= state.value.playlist.length) return;
    state.value = state.value.copyWith(currentIndex: index, clearError: true);
    try {
      await _player.seek(Duration.zero, index: index);
      await _player.play();
    } catch (_) {
      state.value = state.value.copyWith(
        errorMessage: 'تعذر الانتقال إلى السورة المحددة.',
      );
    }
  }

  Future<void> seek(Duration position) async {
    final maxDur = state.value.duration;
    if (maxDur == Duration.zero) return;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (position > maxDur ? maxDur : position);
    await _player.seek(clamped);
  }

  Future<void> seekForward() async {
    await seek(state.value.position + const Duration(seconds: 10));
  }

  Future<void> seekBackward() async {
    await seek(state.value.position - const Duration(seconds: 10));
  }

  Future<void> toggleShuffle() async {
    final nextVal = !state.value.isShuffleEnabled;
    await _player.setShuffleModeEnabled(nextVal);
    if (nextVal) {
      await _player.shuffle();
    }
    state.value = state.value.copyWith(isShuffleEnabled: nextVal);
  }

  Future<void> toggleRepeat() async {
    final nextVal = !state.value.isRepeatOne;
    await _player.setLoopMode(nextVal ? LoopMode.one : LoopMode.off);
    state.value = state.value.copyWith(isRepeatOne: nextVal);
  }

  Future<void> stop() async {
    await _player.stop();
    state.value = const AppAudioState();
  }

  Future<void> dispose() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    await _player.dispose();
    state.dispose();
  }
}
