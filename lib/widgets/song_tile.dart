import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/playlist_provider.dart';

class SongTile extends StatelessWidget {
  final SongModel song;
  final VoidCallback onTap;

  const SongTile({super.key, required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      // 1. Ảnh bìa bài hát
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: song.albumArt != null
            ? Image.file(
                File(song.albumArt!),
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),

      // 2. Tên bài hát & Ca sĩ
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        song.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),

      // 3. Sự kiện bấm vào để nghe
      onTap: onTap,

      // 4. Nút Menu 3 chấm (Để thêm vào Playlist)
      trailing: IconButton(
        icon: const Icon(Icons.more_vert, color: Colors.grey),
        onPressed: () {
          _showAddToPlaylistBottomSheet(context);
        },
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 50,
      height: 50,
      color: Colors.grey[800],
      child: const Icon(Icons.music_note, color: Colors.white),
    );
  }

  // --- HÀM HIỆN MENU CHỌN PLAYLIST ---
  void _showAddToPlaylistBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Consumer<PlaylistProvider>(
          builder: (context, provider, child) {
            final isFav = provider.isFavorite(song.filePath);

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Thêm vào...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 1. Thêm/Xóa Yêu thích
                  ListTile(
                    leading: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.redAccent : Colors.white,
                    ),
                    title: Text(
                      isFav ? 'Bỏ thích' : 'Yêu thích',
                      style: const TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      provider.toggleFavorite(song.filePath);
                      Navigator.pop(ctx);
                      _showSnackBar(
                        context,
                        isFav
                            ? 'Đã xóa khỏi Yêu thích'
                            : 'Đã thêm vào Yêu thích',
                      );
                    },
                  ),

                  const Divider(color: Colors.grey),

                  // 2. Danh sách các thư mục tự tạo
                  if (provider.playlists.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Chưa có thư mục nào',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    ...provider.playlists.keys.map(
                      (playlistName) {
                        final isInPlaylist = provider.playlists[playlistName]!
                            .contains(song.filePath);

                        return ListTile(
                          leading: Icon(
                            isInPlaylist ? Icons.check_box : Icons.folder_open,
                            color: isInPlaylist
                                ? Colors.blueAccent
                                : Colors.white,
                          ),
                          title: Text(
                            playlistName,
                            style: TextStyle(
                              color: isInPlaylist
                                  ? Colors.blueAccent
                                  : Colors.white,
                            ),
                          ),
                          onTap: () {
                            if (!isInPlaylist) {
                              provider.addToPlaylist(
                                playlistName,
                                song.filePath,
                              );
                              _showSnackBar(
                                context,
                                'Đã thêm vào $playlistName',
                              );
                            } else {
                              _showSnackBar(
                                context,
                                'Bài hát đã có trong thư mục này',
                              );
                            }
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ), // Xóa .toList() ở đây vì spread operator (...) đã xử lý rồi
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
