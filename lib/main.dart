import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const LiowApp());
}

class LiowApp extends StatelessWidget {
  const LiowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const VideoFeedScreen(),
    const LiveStreamScreen(),
    const Center(child: Text('Profil Sayfası - Liow', style: TextStyle(fontSize: 20))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ana Sayfa'),
          BottomNavigationBarItem(icon: Icon(Icons.live_tv, color: Colors.redAccent), label: 'Canlı'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class VideoFeedScreen extends StatelessWidget {
  const VideoFeedScreen({super.key});

  final List> demoVideos = const [
    {
      'url': 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'user': '@liow_official',
      'desc': 'Liow uygulamasına hoş geldin! İlk test videosu 🚀'
    },
    {
      'url': 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      'user': '@kurucu',
      'desc': 'Kaydırarak diğer videolara geçebilirsin #liow #yeni'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: demoVideos.length,
      itemBuilder: (context, index) {
        return VideoPlayerItem(
          videoUrl: demoVideos[index]['url']!,
          username: demoVideos[index]['user']!,
          description: demoVideos[index]['desc']!,
        );
      },
    );
  }
}

class VideoPlayerItem extends StatefulWidget {
  final String videoUrl;
  final String username;
  final String description;

  const VideoPlayerItem({
    super.key,
    required this.videoUrl,
    required this.username,
    required this.description,
  });

  @override
  State<VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<VideoPlayerItem> {
  late VideoPlayerController _controller;
  bool isLiked = false;
  int likeCount = 142;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
        _controller.setLooping(true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _controller.value.isPlaying ? _controller.pause() : _controller.play();
            });
          },
          child: _controller.value.isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                )
              : const Center(child: CircularProgressIndicator(color: Colors.white)),
        ),
        const Positioned(
          top: 50,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              'Liow',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, shadows: [
                Shadow(blurRadius: 10, color: Colors.black),
              ]),
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: 15,
          right: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.username, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(widget.description, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
        Positioned(
          bottom: 30,
          right: 12,
          child: Column(
            children: [
              IconButton(
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : Colors.white,
                  size: 35,
                ),
                onPressed: () {
                  setState(() {
                    isLiked = !isLiked;
                    likeCount += isLiked ? 1 : -1;
                  });
                },
              ),
              Text('$likeCount', style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 15),
              IconButton(
                icon: const Icon(Icons.comment, color: Colors.white, size: 32),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Yorumlar paneli yakında!')),
                  );
                },
              ),
              const Text('24', style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 15),
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white, size: 32),
                onPressed: () {},
              ),
              const Text('Paylaş', style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class LiveStreamScreen extends StatefulWidget {
  const LiveStreamScreen({super.key});

  @override
  State<LiveStreamScreen> createState() => _LiveStreamScreenState();
}

class _LiveStreamScreenState extends State<LiveStreamScreen> {
  String statusText = 'Canlı yayına hazır.';
  bool isLive = false;

  Future<void> _startLive() async {
    var cameraStatus = await Permission.camera.request();
    var micStatus = await Permission.microphone.request();

    if (cameraStatus.isGranted && micStatus.isGranted) {
      setState(() {
        isLive = true;
        statusText = 'CANLI YAYINDASIN! (Kamera akışı bağlanmaya hazır)';
      });
    } else {
      setState(() {
        statusText = 'Yayın için kamera ve mikrofon izni gerekli!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isLive ? Icons.sensors : Icons.videocam,
                size: 80,
                color: isLive ? Colors.redAccent : Colors.white70,
              ),
              const SizedBox(height: 20),
              Text(
                statusText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLive ? Colors.grey : Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                onPressed: () {
                  if (isLive) {
                    setState(() {
                      isLive = false;
                      statusText = 'Yayın sonlandırıldı.';
                    });
                  } else {
                    _startLive();
                  }
                },
                child: Text(
                  isLive ? 'Yayını Bitir' : 'Canlı Yayın Başlat',
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
