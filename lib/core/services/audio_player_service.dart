import 'dart:async';

import 'package:audio_session/audio_session.dart';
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
    this.isReconnecting = false,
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
  final bool isReconnecting;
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
    bool? isReconnecting,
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
      isReconnecting: isReconnecting ?? this.isReconnecting,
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
    isReconnecting,
    isShuffleEnabled,
    isRepeatOne,
    position,
    duration,
    errorMessage,
  ];
}

class AudioPlayerService {
  AudioPlayerService()
    : _player = AudioPlayer(
        androidApplyAudioAttributes: true,
        handleInterruptions: true,
        audioLoadConfiguration: const AudioLoadConfiguration(
          androidLoadControl: AndroidLoadControl(
            minBufferDuration: Duration(seconds: 20),
            maxBufferDuration: Duration(seconds: 60),
            bufferForPlaybackDuration: Duration(milliseconds: 2000),
            bufferForPlaybackAfterRebufferDuration: Duration(seconds: 4),
          ),
        ),
      ) {
    unawaited(_initAudioSession());
    _subscriptions = [
      _player.playerStateStream.listen((playerState) {
        final processing = playerState.processingState;
        final buffering =
            processing == ProcessingState.loading ||
            processing == ProcessingState.buffering;
        final current = state.value.currentTrack;

        if (playerState.playing && processing == ProcessingState.ready) {
          _startStabilityResetTimer();
        } else {
          _stabilityTimer?.cancel();
        }

        state.value = state.value.copyWith(
          isPlaying: playerState.playing,
          isBuffering: buffering,
          isReconnecting: buffering && _liveReconnectAttempts > 0,
        );

        if (processing == ProcessingState.completed) {
          if (current != null && current.isLiveStream) {
            // Live Icecast/Shoutcast streams can hit TCP EOF or chunk boundaries.
            // Reconnect automatically if the user didn't pause/stop!
            if (_userWantsPlaying) {
              _scheduleLiveReconnect(current);
            }
          } else if (state.value.isRepeatOne) {
            unawaited(_player.seek(Duration.zero));
            unawaited(_player.play());
          } else if (state.value.playlist.length > 1) {
            unawaited(next());
          }
        }
      }),
      _player.playbackEventStream.listen(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('AudioPlayerService stream error: $error');
          final current = state.value.currentTrack;
          if (current != null && current.isLiveStream && _userWantsPlaying) {
            _scheduleLiveReconnect(current);
          } else {
            state.value = state.value.copyWith(
              isBuffering: false,
              isPlaying: false,
              isReconnecting: false,
              errorMessage: 'انقطع الاتصال بالصوت. حاول مجدداً.',
            );
          }
        },
      ),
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

  static const int _maxLiveReconnectAttempts = 6;

  final AudioPlayer _player;
  final ValueNotifier<AppAudioState> state = ValueNotifier(
    const AppAudioState(),
  );
  late final List<StreamSubscription<dynamic>> _subscriptions;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;
  AudioSession? _audioSession;

  bool _userWantsPlaying = false;
  int _liveReconnectAttempts = 0;
  int _playGeneration = 0;
  Timer? _reconnectTimer;
  Timer? _stabilityTimer;

  Future<void> _initAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _audioSession = session;

      _interruptionSub = session.interruptionEventStream.listen((event) {
        if (event.begin) {
          if (event.type == AudioInterruptionType.pause ||
              event.type == AudioInterruptionType.unknown) {
            unawaited(_player.pause());
          }
        } else if (event.type == AudioInterruptionType.pause &&
            _userWantsPlaying) {
          unawaited(_player.play());
        }
      });

      _noisySub = session.becomingNoisyEventStream.listen((_) {
        _userWantsPlaying = false;
        _cancelReconnectTimers();
        unawaited(_player.pause());
      });
    } catch (e) {
      debugPrint('AudioPlayerService AudioSession init error: $e');
    }
  }

  void _startStabilityResetTimer() {
    if (_liveReconnectAttempts == 0) return;
    _stabilityTimer?.cancel();
    _stabilityTimer = Timer(const Duration(seconds: 15), () {
      _liveReconnectAttempts = 0;
    });
  }

  void _cancelReconnectTimers() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _stabilityTimer?.cancel();
    _stabilityTimer = null;
  }

  void _scheduleLiveReconnect(AudioTrack track) {
    if (!_userWantsPlaying || _reconnectTimer != null) return;
    if (_liveReconnectAttempts >= _maxLiveReconnectAttempts) {
      _userWantsPlaying = false;
      state.value = state.value.copyWith(
        isBuffering: false,
        isPlaying: false,
        isReconnecting: false,
        errorMessage:
            'توقف البث المباشر بسبب ضعف الاتصال. اضغط لإعادة التشغيل.',
      );
      return;
    }

    _liveReconnectAttempts++;
    final delaySeconds = (_liveReconnectAttempts * 2).clamp(2, 10);
    final generation = _playGeneration;

    state.value = state.value.copyWith(
      isBuffering: true,
      isReconnecting: true,
      clearError: true,
    );

    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () async {
      _reconnectTimer = null;
      if (!_userWantsPlaying || generation != _playGeneration) return;
      try {
        await _audioSession?.setActive(true);
        await _player.setUrl(track.url);
        if (!_userWantsPlaying || generation != _playGeneration) return;
        await _player.play();
      } catch (_) {
        if (_userWantsPlaying && generation == _playGeneration) {
          _scheduleLiveReconnect(track);
        }
      }
    });
  }

  Future<void> playPlaylist(
    List<AudioTrack> tracks, {
    int initialIndex = 0,
  }) async {
    if (tracks.isEmpty) return;
    final safeIndex = initialIndex.clamp(0, tracks.length - 1);
    final selectedTrack = tracks[safeIndex];

    _playGeneration++;
    _cancelReconnectTimers();
    _liveReconnectAttempts = 0;
    _userWantsPlaying = true;

    state.value = state.value.copyWith(
      playlist: tracks,
      currentIndex: safeIndex,
      isBuffering: true,
      isReconnecting: false,
      position: Duration.zero,
      duration: Duration.zero,
      clearError: true,
    );

    try {
      await _audioSession?.setActive(true);

      if (tracks.length == 1 && selectedTrack.isLiveStream) {
        // Use direct setUrl for Icecast/Shoutcast live radio streams so ExoPlayer
        // handles live windows cleanly without playlist-end glitches.
        await _player.setLoopMode(LoopMode.off);
        await _player.setUrl(selectedTrack.url);
        await _player.play();
      } else {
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
      }
    } catch (e) {
      if (selectedTrack.isLiveStream && _userWantsPlaying) {
        _scheduleLiveReconnect(selectedTrack);
      } else {
        _userWantsPlaying = false;
        state.value = state.value.copyWith(
          isBuffering: false,
          isPlaying: false,
          isReconnecting: false,
          errorMessage: 'تعذر تشغيل الملف الصوتي. تأكد من الاتصال بالإنترنت.',
        );
      }
    }
  }

  Future<void> playSingleTrack(AudioTrack track) async {
    await playPlaylist([track], initialIndex: 0);
  }

  Future<void> togglePlayPause() async {
    final current = state.value.currentTrack;
    if (current == null) return;
    if (_player.playing || state.value.isReconnecting) {
      _userWantsPlaying = false;
      _cancelReconnectTimers();
      state.value = state.value.copyWith(isReconnecting: false);
      await _player.pause();
    } else {
      if (current.isLiveStream) {
        // Re-join live edge cleanly instead of resuming stale buffer.
        await playSingleTrack(current);
      } else {
        _userWantsPlaying = true;
        await _audioSession?.setActive(true);
        await _player.play();
      }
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
    _userWantsPlaying = true;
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
    _playGeneration++;
    _userWantsPlaying = false;
    _liveReconnectAttempts = 0;
    _cancelReconnectTimers();
    await _player.stop();
    state.value = const AppAudioState();
  }

  Future<void> dispose() async {
    _cancelReconnectTimers();
    await _interruptionSub?.cancel();
    await _noisySub?.cancel();
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    await _player.dispose();
    state.dispose();
  }
}
