import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';

class PlaylistScreen extends StatelessWidget {
  final String playlistName;
  final bool isFavorite;

  const PlaylistScreen({
    super.key,
    required this.playlistName,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF191414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(playlistName, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!isFavorite)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _confirmDelete(context),
            ),
        ],
      ),
      body: Consumer2<PlaylistProvider, AudioProvider>(
        builder: (context, playlistProvider, audioProvider, child) {
          List<String> songPaths;
          if (isFavorite) {
            songPaths = playlistProvider.favorites;
          } else {
            songPaths = playlistProvider.playlists[playlistName] ?? [];
          }

          final songsInPlaylist = audioProvider.allSongs
              .where((song) => songPaths.contains(song.filePath))
              .toList();

          if (songsInPlaylist.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.music_off, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    isFavorite ? 'Chưa có bài yêu thích' : 'Thư mục trống',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: songsInPlaylist.length,
                  itemBuilder: (context, index) {
                    final song = songsInPlaylist[index];
                    return SongTile(
                      song: song,
                      onTap: () {
                        context.read<AudioProvider>().setPlaylist(
                          songsInPlaylist,
                          index,
                        );
                      },
                    );
                  },
                ),
              ),
              if (audioProvider.currentSong != null) const SizedBox(height: 80),
            ],
          );
        },
      ),
      bottomSheet: Consumer<AudioProvider>(
        builder: (context, provider, child) {
          if (provider.currentSong == null) return const SizedBox.shrink();
          return const MiniPlayer();
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Xóa thư mục?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Bạn chắc chắn muốn xóa "$playlistName"?',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<PlaylistProvider>().deletePlaylist(playlistName);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
