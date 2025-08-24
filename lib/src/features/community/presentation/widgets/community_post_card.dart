import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/community_post.dart';

class CommunityPostCard extends StatelessWidget {
  final CommunityPost post;
  const CommunityPostCard({Key? key, required this.post}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post.imageUrl != null)
            CachedNetworkImage(
              imageUrl: post.imageUrl!,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (ctx, url) => const SizedBox(
                  height: 160,
                  child: Center(child: CircularProgressIndicator())),
              errorWidget: (ctx, url, err) => const SizedBox(
                  height: 160, child: Center(child: Icon(Icons.broken_image))),
            ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(post.description,
                    maxLines: 3, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Text('By ${post.authorName}',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
