import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';
import '../services/audio_player_service.dart';
import '../services/storage_service.dart';

class AudioProvider extends ChangeNotifier {
  final AudioPlayerService _audioService;
  final StorageService _storageService;

  // Danh sách nhạc đang phát (Playlist hiện tại)
  List<SongModel> _playlist = [];

  // Danh sách TỔNG tất cả bài hát (Dùng cho Thư viện tra cứu)
  List<SongModel> _allSongs = [];

  int _currentIndex = 0;
  bool _isShuffleEnabled = false;
  LoopMode _loopMode = LoopMode.off;

  AudioProvider(this._audioService, this._storageService) {
    _init();
  }

  // --- GETTERS ---
  List<SongModel> get playlist => _playlist;
  List<SongModel> get allSongs => _allSongs; // Getter cho danh sách tổng
  int get currentIndex => _currentIndex;
  SongModel? get currentSong =>
      _playlist.isEmpty ? null : _playlist[_currentIndex];
  bool get isShuffleEnabled => _isShuffleEnabled;
  LoopMode get loopMode => _loopMode;

  Stream<Duration> get positionStream => _audioService.positionStream;
  Stream<PlaybackState> get playbackStateStream =>
      _audioService.playbackStateStream;
  Stream<bool> get playingStream => _audioService.playingStream;

  // --- KHỞI TẠO ---
  Future<void> _init() async {
    _isShuffleEnabled = await _storageService.getShuffleState();
    final repeatMode = await _storageService.getRepeatMode();
    _loopMode = LoopMode.values[repeatMode];
    await _audioService.setLoopMode(_loopMode);

    final volume = await _storageService.getVolume();
    await _audioService.setVolume(volume);

    // Lắng nghe trạng thái để tự chuyển bài
    _audioService.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        next();
      }
    });
  }

  // --- LOGIC MỚI CHO THƯ VIỆN ---
  void setAllSongs(List<SongModel> songs) {
    _allSongs = songs;
    notifyListeners();
  }

  // --- CÁC HÀM ĐIỀU KHIỂN NHẠC ---
  Future<void> setPlaylist(List<SongModel> songs, int startIndex) async {
    _playlist = songs;
    _currentIndex = startIndex;
    await _playSongAtIndex(_currentIndex);
    notifyListeners();
  }

  Future<void> _playSongAtIndex(int index) async {
    if (index < 0 || index >= _playlist.length) return;
    _currentIndex = index;
    final song = _playlist[index];

    // Gọi service để tải và phát nhạc
    await _audioService.loadAudio(song.filePath);
    await _audioService.play();

    await _storageService.saveLastPlayed(song.id);
    notifyListeners();
  }

  Future<void> playPause() async {
    if (_audioService.isPlaying) {
      await _audioService.pause();
    } else {
      await _audioService.play();
    }
    notifyListeners();
  }

  Future<void> next() async {
    if (_playlist.isEmpty) return;

    // TRƯỜNG HỢP 1: Đang bật Shuffle (Trộn bài)
    if (_isShuffleEnabled) {
      // Logic hiện tại: Bốc ngẫu nhiên 1 bài bất kỳ
      // (Mặc định Shuffle sẽ chơi liên tục không dừng)
      _currentIndex = _getRandomIndex();
    }
    // TRƯỜNG HỢP 2: Chạy tuần tự (Normal)
    else {
      // Kiểm tra xem đây có phải bài cuối cùng trong danh sách không?
      bool isLastSong = _currentIndex >= _playlist.length - 1;

      if (isLastSong) {
        // Nếu đang ở chế độ "Không lặp" (Off) -> Dừng lại
        if (_loopMode == LoopMode.off) {
          await _audioService.pause(); // Dừng nhạc
          await _audioService.seek(
            Duration.zero,
          ); // Tua về đầu bài (để sẵn sàng phát lại)
          return; // THOÁT HÀM NGAY, không phát bài tiếp theo
        }
        // Nếu LoopMode là All hoặc One (One thường tự handle nhưng cứ an toàn)
        // Thì quay về bài đầu tiên
        _currentIndex = 0;
      } else {
        // Chưa hết danh sách -> Tăng index lên bài tiếp theo
        _currentIndex++;
      }
    }

    // Phát bài hát tại index mới (Chỉ chạy xuống đây nếu không bị return ở trên)
    await _playSongAtIndex(_currentIndex);
  }

  Future<void> previous() async {
    if (_playlist.isEmpty) return;

    if (_audioService.currentPosition.inSeconds > 3) {
      await _audioService.seek(Duration.zero);
    } else {
      if (_isShuffleEnabled) {
        _currentIndex = _getRandomIndex();
      } else {
        _currentIndex =
            (_currentIndex - 1 + _playlist.length) % _playlist.length;
      }
      await _playSongAtIndex(_currentIndex);
    }
  }

  Future<void> seek(Duration position) async {
    await _audioService.seek(position);
  }

  Future<void> toggleShuffle() async {
    _isShuffleEnabled = !_isShuffleEnabled;
    await _storageService.saveShuffleState(_isShuffleEnabled);
    notifyListeners();
  }

  Future<void> toggleRepeat() async {
    // Logic 3 chế độ: Off -> All -> One -> Off
    switch (_loopMode) {
      case LoopMode.off:
        _loopMode = LoopMode.all;
        break;
      case LoopMode.all:
        _loopMode = LoopMode.one;
        break;
      case LoopMode.one:
        _loopMode = LoopMode.off;
        break;
    }
    await _audioService.setLoopMode(_loopMode);
    await _storageService.saveRepeatMode(_loopMode.index);
    notifyListeners();
  }

  int _getRandomIndex() {
    return DateTime.now().millisecondsSinceEpoch % _playlist.length;
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}
