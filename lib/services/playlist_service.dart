// 1. Sửa dòng import thư viện này:
import 'package:on_audio_query/on_audio_query.dart' as query; // Thêm 'as query'
import '../models/song_model.dart';

class PlaylistService {
  final query.OnAudioQuery _audioQuery =
      query.OnAudioQuery(); // Thêm 'query.' vào trước

  Future<List<SongModel>> getAllSongs() async {
    try {
      // Thêm 'query.' vào trước SongSortType, OrderType, UriType
      final List<dynamic> audioList = await _audioQuery.querySongs(
        sortType: query.SongSortType.TITLE,
        orderType: query.OrderType.ASC_OR_SMALLER,
        uriType: query.UriType.EXTERNAL,
        ignoreCase: true,
      );
      // Giữ nguyên logic map
      return audioList.map((audio) => SongModel.fromAudioQuery(audio)).toList();
    } catch (e) {
      throw Exception('Error loading songs: $e');
    }
  }
}
