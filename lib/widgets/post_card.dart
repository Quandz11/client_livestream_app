import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/post.dart';
import '../utils/time_utils.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onUserTap;

  const PostCard({
    super.key,
    required this.post,
    this.onTap,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onUserTap,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundImage: post.user.avatarUrl != null
                        ? CachedNetworkImageProvider(post.user.avatarUrl!)
                        : null,
                    child: post.user.avatarUrl == null
                        ? Text(
                            post.user.fullName.isNotEmpty 
                                ? post.user.fullName[0].toUpperCase()
                                : post.user.username[0].toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: onUserTap,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              post.user.fullName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (post.user.isVerified) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.verified,
                                size: 16,
                                color: theme.primaryColor,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '@${post.user.username}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  TimeUtils.formatTimeAgo(post.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // Post content
          if (post.caption?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                post.caption!,
                style: theme.textTheme.bodyMedium,
              ),
            ),

          // Location
          if (post.location?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    post.location!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

          // Media content
          if (post.mediaUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _buildMediaContent(context),
            ),

          // Tags
          if (post.tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: post.tags
                    .map(
                      (tag) => GestureDetector(
                        onTap: () {
                          // Handle tag tap - search for posts with this tag
                        },
                        child: Text(
                          '#$tag',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: Row(
              children: [
                // Like button
                IconButton(
                  onPressed: onLike,
                  icon: Icon(
                    post.isLiked ? Icons.favorite : Icons.favorite_border,
                    color: post.isLiked ? Colors.red : null,
                  ),
                ),
                Text(
                  _formatCount(post.likeCount),
                  style: theme.textTheme.bodySmall,
                ),

                const SizedBox(width: 16),

                // Comment button
                IconButton(
                  onPressed: onComment ?? onTap,
                  icon: const Icon(Icons.chat_bubble_outline),
                ),
                Text(
                  _formatCount(post.commentCount),
                  style: theme.textTheme.bodySmall,
                ),

                const SizedBox(width: 16),

                // Share button
                IconButton(
                  onPressed: onShare,
                  icon: Icon(
                    post.isShared ? Icons.share : Icons.share_outlined,
                    color: post.isShared ? theme.primaryColor : null,
                  ),
                ),
                Text(
                  _formatCount(post.shareCount),
                  style: theme.textTheme.bodySmall,
                ),

                const Spacer(),

                // Privacy indicator
                Icon(
                  post.isPublic ? Icons.public : Icons.lock,
                  size: 16,
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaContent(BuildContext context) {
    if (post.mediaUrls.isEmpty) return const SizedBox.shrink();

    if (post.mediaUrls.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: post.mediaUrls.first,
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            height: 200,
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            height: 200,
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: const Center(
              child: Icon(Icons.broken_image),
            ),
          ),
        ),
      );
    }

    // Multiple images - grid layout
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 200,
        child: post.mediaUrls.length == 2
            ? Row(
                children: [
                  Expanded(child: _buildMediaItem(post.mediaUrls[0])),
                  const SizedBox(width: 2),
                  Expanded(child: _buildMediaItem(post.mediaUrls[1])),
                ],
              )
            : GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                itemCount: post.mediaUrls.length > 4 ? 4 : post.mediaUrls.length,
                itemBuilder: (context, index) {
                  if (index == 3 && post.mediaUrls.length > 4) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildMediaItem(post.mediaUrls[index]),
                        Container(
                          color: Colors.black54,
                          child: Center(
                            child: Text(
                              '+${post.mediaUrls.length - 3}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  return _buildMediaItem(post.mediaUrls[index]);
                },
              ),
      ),
    );
  }

  Widget _buildMediaItem(String imageUrl) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: Theme.of(context).colorScheme.surfaceVariant,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Theme.of(context).colorScheme.surfaceVariant,
        child: const Center(
          child: Icon(Icons.broken_image),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count < 1000) return count.toString();
    if (count < 1000000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '${(count / 1000000).toStringAsFixed(1)}M';
  }
}
