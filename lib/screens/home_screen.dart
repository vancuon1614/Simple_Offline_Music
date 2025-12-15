import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../services/playlist_service.dart';
import '../services/permission_service.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';
import 'playlist_screen.dart'; // <--- QUAN TRỌNG: Import màn hình playlist

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    const HomeTab(),
    const LibraryTab(),
    const SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF191414),
      body: Column(
        children: [
          Expanded(child: _pages[_currentIndex]),
          Consumer<AudioProvider>(
            builder: (context, provider, child) {
              if (provider.currentSong == null) return const SizedBox.shrink();
              return const MiniPlayer();
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.grey[900],
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music),
            label: 'Thư viện',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Cài đặt'),
        ],
      ),
    );
  }
}

// --- TAB 1: TRANG CHỦ ---
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState(); // <--- ĐÃ SỬA LỖI Ở ĐÂY
}

class _HomeTabState extends State<HomeTab> {
  final PlaylistService _playlistService = PlaylistService();
  final PermissionService _permissionService = PermissionService();
  List<SongModel> _songs = [];
  bool _isLoading = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    _hasPermission = await _permissionService.requestPermission();
    if (_hasPermission) await _loadSongs();
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadSongs() async {
    try {
      final songs = await _playlistService.getAllSongs();
      if (!mounted) return;

      // Lưu danh sách tổng vào Provider để dùng cho Thư viện
      context.read<AudioProvider>().setAllSongs(songs);

      setState(() => _songs = List<SongModel>.from(songs));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Music',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: () => showSearch(
                    context: context,
                    delegate: SongSearchDelegate(_songs),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : !_hasPermission
                ? const Center(
                    child: Text(
                      'Cần quyền truy cập bộ nhớ',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : _songs.isEmpty
                ? const Center(
                    child: Text(
                      'Không tìm thấy bài hát',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : ListView.builder(
                    itemCount: _songs.length,
                    itemBuilder: (context, index) {
                      return SongTile(
                        song: _songs[index],
                        onTap: () => context.read<AudioProvider>().setPlaylist(
                          _songs,
                          index,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// --- TAB 2: THƯ VIỆN ---
class LibraryTab extends StatelessWidget {
  const LibraryTab({super.key});

  void _showCreatePlaylistDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Tạo thư mục mới',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Tên thư mục',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<PlaylistProvider>().createPlaylist(
                  controller.text,
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Tạo', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaylistProvider>(
      builder: (context, provider, child) {
        final playlists = provider.playlists.keys.toList();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              const Text(
                'Thư viện',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: playlists.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildFolderCard(
                        icon: Icons.favorite,
                        color: Colors.redAccent,
                        title: 'Yêu thích',
                        count: provider.favorites.length,
                        onTap: () {
                          // --- ĐÃ THÊM LOGIC MỞ MÀN HÌNH YÊU THÍCH ---
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PlaylistScreen(
                                playlistName: 'Yêu thích',
                                isFavorite: true,
                              ),
                            ),
                          );
                        },
                      );
                    }
                    if (index == 1) {
                      return GestureDetector(
                        onTap: () => _showCreatePlaylistDialog(context),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[850],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey, width: 1),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, color: Colors.white, size: 40),
                              SizedBox(height: 8),
                              Text(
                                'Tạo mới',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final playlistName = playlists[index - 2];
                    final count = provider.playlists[playlistName]?.length ?? 0;
                    return _buildFolderCard(
                      icon: Icons.folder,
                      color: Colors.blueAccent,
                      title: playlistName,
                      count: count,
                      onTap: () {
                        // --- ĐÃ THÊM LOGIC MỞ THƯ MỤC TỰ TẠO ---
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlaylistScreen(
                              playlistName: playlistName,
                              isFavorite: false,
                            ),
                          ),
                        );
                      },
                      onLongPress: () => context
                          .read<PlaylistProvider>()
                          .deletePlaylist(playlistName),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFolderCard({
    required IconData icon,
    required Color color,
    required String title,
    required int count,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$count bài hát',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- TAB 3: CÀI ĐẶT ---
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Cài đặt',
        style: TextStyle(color: Colors.white, fontSize: 20),
      ),
    );
  }
}

// --- TÌM KIẾM ---
class SongSearchDelegate extends SearchDelegate {
  final List<SongModel> songs;
  SongSearchDelegate(this.songs);
  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
  ];
  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );
  @override
  Widget buildResults(BuildContext context) => _buildList(context);
  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final results = songs
        .where(
          (s) =>
              s.title.toLowerCase().contains(query.toLowerCase()) ||
              s.artist.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    return Container(
      color: const Color(0xFF191414),
      child: ListView.builder(
        itemCount: results.length,
        itemBuilder: (context, index) {
          final song = results[index];
          return SongTile(
            song: song,
            onTap: () {
              context.read<AudioProvider>().setPlaylist(
                songs,
                songs.indexOf(song),
              );
              close(context, null);
            },
          );
        },
      ),
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) => Theme.of(context).copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[900],
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      hintStyle: TextStyle(color: Colors.grey),
      border: InputBorder.none,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(color: Colors.white, fontSize: 18),
    ),
  );
}
