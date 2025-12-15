import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart'; // Cần để dùng LoopMode
import '../providers/audio_provider.dart';

class PlayerControls extends StatelessWidget {
  final AudioProvider provider;

  const PlayerControls({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- HÀNG 1: CÁC CHỨC NĂNG PHỤ (TRỘN BÀI & LẶP LẠI) ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Nút Trộn bài (Shuffle)
              IconButton(
                icon: const Icon(Icons.shuffle),
                // Nếu bật thì màu xanh, tắt thì màu xám
                color: provider.isShuffleEnabled ? Colors.green : Colors.grey,
                iconSize: 26,
                onPressed: provider.toggleShuffle,
              ),

              // Nút Lặp lại (Repeat) - Nằm ở góc phải trên
              IconButton(
                icon: Icon(
                  provider.loopMode == LoopMode.one
                      ? Icons.repeat_one
                      : Icons.repeat,
                ),
                color: provider.loopMode == LoopMode.off
                    ? Colors.grey
                    : Colors.green,
                iconSize: 26,
                onPressed: provider.toggleRepeat,
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // --- HÀNG 2: ĐIỀU KHIỂN CHÍNH (PREV - PLAY - NEXT) ---
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Nút Previous (Lùi bài)
            IconButton(
              icon: const Icon(Icons.skip_previous_rounded),
              color: Colors.white,
              iconSize: 50, // Kích thước lớn
              onPressed: provider.previous,
            ),

            const SizedBox(width: 25), // Khoảng cách
            // 2. Nút Play/Pause (Hình tròn to ở giữa)
            StreamBuilder<bool>(
              stream: provider.playingStream,
              builder: (context, snapshot) {
                final isPlaying = snapshot.data ?? false;
                return Container(
                  width: 75,
                  height: 75,
                  decoration: const BoxDecoration(
                    color: Colors.green, // Màu nền nút Play
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    color: Colors.white,
                    iconSize: 45,
                    onPressed: provider.playPause,
                  ),
                );
              },
            ),

            const SizedBox(width: 25),

            // 3. Nút Next (Qua bài) - ĐÃ SỬA THÀNH NÚT NEXT
            IconButton(
              icon: const Icon(Icons.skip_next_rounded),
              color: Colors.white,
              iconSize: 50,
              onPressed: provider.next,
            ),
          ],
        ),
      ],
    );
  }
}
