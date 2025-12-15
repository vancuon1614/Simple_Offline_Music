import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import '../services/audio_player_service.dart';
import '../widgets/player_controls.dart';
import '../widgets/progress_bar.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF191414),
      body: Consumer<AudioProvider>(
        builder: (context, provider, child) {
          final song = provider.currentSong;
          if (song == null) return Center(child: Text('No song playing'));

          return SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text('Now Playing', style: TextStyle(color: Colors.white)),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 300,
                          height: 300,
                          child: song.albumArt != null
                              ? Image.file(
                                  File(song.albumArt!),
                                  fit: BoxFit.cover,
                                )
                              : Icon(
                                  Icons.music_note,
                                  size: 100,
                                  color: Colors.grey,
                                ),
                        ),
                        SizedBox(height: 40),
                        Text(
                          song.title,
                          style: TextStyle(color: Colors.white, fontSize: 24),
                        ),
                        Text(
                          song.artist,
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                        SizedBox(height: 40),
                        StreamBuilder<PlaybackState>(
                          stream: provider.playbackStateStream,
                          builder: (context, snapshot) {
                            final state = snapshot.data;
                            final duration = state?.duration ?? Duration.zero;
                            final position = state?.position ?? Duration.zero;

                            // --- ĐOẠN FIX LỖI MÀN HÌNH ĐỎ ---
                            // Nếu position chạy lố qua duration, ép nó bằng duration
                            final validPosition = position > duration
                                ? duration
                                : position;
                            // --------------------------------

                            return ProgressBar(
                              position: validPosition, // Dùng biến đã sửa lỗi
                              duration: duration,
                              onSeek: (pos) => provider.seek(pos),
                            );
                          },
                        ),
                        SizedBox(height: 20),
                        PlayerControls(provider: provider),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
