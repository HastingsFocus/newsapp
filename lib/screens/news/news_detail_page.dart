import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:webview_flutter/webview_flutter.dart';

class NewsDetailPage extends StatefulWidget {
  final String newsId; // Unique ID for the article
  final String title;
  final String? description;
  final String? imageUrl;
  final String? content;
  final String? url;
  final String? author;
  final String? publishedAt;

  const NewsDetailPage({
    super.key,
    required this.newsId,
    required this.title,
    this.description,
    this.imageUrl,
    this.content,
    this.url,
    this.author,
    this.publishedAt,
  });

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  WebViewController? _controller;
  bool _isLoadingWebView = false;
  final TextEditingController _commentController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();

    // Load WebView if no content
    if ((widget.content == null || widget.content!.isEmpty) &&
        widget.url != null &&
        widget.url!.isNotEmpty) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              setState(() => _isLoadingWebView = false);
            },
            onWebResourceError: (_) {
              setState(() => _isLoadingWebView = false);
            },
          ),
        );
      _controller!.loadRequest(Uri.parse(widget.url!));
      _isLoadingWebView = true;
    }
  }

  void _openComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          children: [
            Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.only(top: 8, bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("comments")
                    .where("newsId", isEqualTo: widget.newsId)
                    .orderBy("timestamp", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(child: Text("No comments yet."));
                  }

                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return ListTile(
                        title: Text(data['text'] ?? ''),
                        subtitle: Text(data['author'] ?? 'Anonymous'),
                        trailing: data['timestamp'] != null
                            ? Text(
                          (data['timestamp'] as Timestamp)
                              .toDate()
                              .toLocal()
                              .toString()
                              .split(".")[0],
                          style: const TextStyle(fontSize: 10),
                        )
                            : null,
                      );
                    }).toList(),
                  );
                },
              ),
            ),
            Padding(
              padding: MediaQuery.of(context).viewInsets,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        hintText: "Add a comment...",
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () async {
                      if (_commentController.text.trim().isEmpty) return;

                      await _firestore.collection("comments").add({
                        "newsId": widget.newsId,
                        "text": _commentController.text.trim(),
                        "author": "User", // replace with actual user
                        "timestamp": FieldValue.serverTimestamp(),
                      });

                      _commentController.clear();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contentToShow = widget.content ?? widget.description;

    return Scaffold(
      appBar: AppBar(
        title:
        Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.comment),
            onPressed: () => _openComments(context),
          ),
        ],
      ),
      body: contentToShow != null && contentToShow.isNotEmpty
          ? SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(widget.imageUrl!),
              ),
            const SizedBox(height: 16),
            if (widget.description != null &&
                widget.description!.isNotEmpty)
              Text(
                widget.description!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            const SizedBox(height: 12),
            if (widget.author != null)
              Text(
                "Author: ${widget.author!}",
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            if (widget.publishedAt != null)
              Text(
                "Published: ${widget.publishedAt!}",
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            const SizedBox(height: 12),
            Text(
              contentToShow,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ),
      )
          : _controller != null
          ? Stack(
        children: [
          WebViewWidget(controller: _controller!),
          if (_isLoadingWebView)
            const Center(child: CircularProgressIndicator()),
        ],
      )
          : const Center(child: Text("No article available.")),
    );
  }
}
