import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommentTile extends ConsumerWidget {
  final String username;
  final String comment;
  final String avatarUrl;

  const CommentTile({
    super.key,
    required this.username,
    required this.comment,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(avatarUrl),
            radius: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: AppStyles.bodyBold(ref),
                ),
                const SizedBox(height: 4),
                Text(
                  comment,
                  style: AppStyles.body(ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
