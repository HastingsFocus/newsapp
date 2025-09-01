import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../widgets/background.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../routes/app_routes.dart';
import '../../providers/settings_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../news/news_detail_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _currentIndex = 0;

  final List<String> _categories = [
    'All',
    'Politics',
    'Agriculture',
    'Sports',
    'Business',
    'Religion',
  ];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> fetchNewsByCategory(String category) {
    return _firestore
        .collection('news')
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final allNews = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          "id": doc.id,
          ...data,
        };
      }).toList();

      if (category.toLowerCase() == 'all') return allNews;

      return allNews
          .where((news) =>
      (news['category'] ?? '').toLowerCase() == category.toLowerCase())
          .toList();
    });
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final settings = ref.watch(settingsProvider);

    final safeIndex =
    (_currentIndex >= 0 && _currentIndex < _categories.length)
        ? _currentIndex
        : 0;
    final currentCategory = _categories[safeIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(currentCategory),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.grey[900],
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: AppColors.accent),
              child: const Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.white),
              title:
              const Text('Logout', style: TextStyle(color: Colors.white)),
              onTap: _logout,
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.white),
              title: const Text('Edit Profile',
                  style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
            ),
            ListTile(
              leading: const Icon(Icons.font_download, color: Colors.white),
              title: const Text('Increase Font Size',
                  style: TextStyle(color: Colors.white)),
              onTap: () => settingsNotifier.increaseFont(),
            ),
            ListTile(
              leading:
              const Icon(Icons.font_download_outlined, color: Colors.white),
              title: const Text('Decrease Font Size',
                  style: TextStyle(color: Colors.white)),
              onTap: () => settingsNotifier.decreaseFont(),
            ),
            ListTile(
              leading: const Icon(Icons.text_fields, color: Colors.white),
              title: Row(
                children: [
                  const Text('Change Font: ',
                      style: TextStyle(color: Colors.white)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: settings.fontFamily,
                      dropdownColor: Colors.grey[900],
                      style: const TextStyle(color: Colors.white),
                      underline: const SizedBox(),
                      items: settingsNotifier.availableFonts.map((font) {
                        return DropdownMenuItem(
                          value: font,
                          child:
                          Text(font, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (String? newFont) {
                        if (newFont != null) {
                          settingsNotifier.setFontFamily(newFont);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: BlackBackground(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: fetchNewsByCategory(currentCategory),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(child: Text('Error loading news'));
            }

            final newsList = snapshot.data ?? [];

            if (newsList.isEmpty) {
              return Center(
                child: Text('No $currentCategory news available'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];
                final imageUrl = (news['image'] ?? '').toString();
                final articleUrl = (news['url'] ?? '').toString();

                return Card(
                  color: Colors.grey[850],
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: imageUrl.isNotEmpty
                        ? Image.network(
                      imageUrl,
                      width: 80,
                      fit: BoxFit.cover,
                    )
                        : Container(
                      width: 80,
                      height: 60,
                      color: Colors.grey[700],
                      child: const Icon(Icons.image, color: Colors.white),
                    ),
                    title: Text(
                      news['title'] ?? '',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: settings.fontSize,
                        fontFamily: settings.fontFamily,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      news['description'] ?? '',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: settings.fontSize - 2,
                        fontFamily: settings.fontFamily,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      // Open NewsDetailPage with WebView fallback
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NewsDetailPage(
                            newsId: news['id'].toString(),
                            title: news['title'] ?? "News",
                            description: news['description'],
                            imageUrl: news['image'],
                            content: news['content'], // optional
                            url: articleUrl, // original URL
                            author: news['author'],
                            publishedAt: news['publishedAt'],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.grey[900],
        selectedItemColor: AppColors.accent,
        unselectedItemColor: Colors.white,
        showUnselectedLabels: true,
        currentIndex: safeIndex,
        onTap: (index) {
          if (index >= 0 && index < _categories.length) {
            setState(() => _currentIndex = index);
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'All'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: 'Politics'),
          BottomNavigationBarItem(icon: Icon(Icons.agriculture), label: 'Agriculture'),
          BottomNavigationBarItem(icon: Icon(Icons.sports_soccer), label: 'Sports'),
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Business'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Religion'),
        ],
      ),
    );
  }
}
