import 'package:flutter/material.dart';

class AgroBookPage extends StatelessWidget {
  const AgroBookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _mockPosts.length,
        itemBuilder: (context, index) {
          final post = _mockPosts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                        child: Text(post.author[0], style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(post.author, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(post.role, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      Text(post.timeAgo, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(post.content, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 12),
                  if (post.hasImage)
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.image, size: 48, color: Colors.grey),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildActionButton(Icons.thumb_up_alt_outlined, 'Like', context),
                      _buildActionButton(Icons.comment_outlined, 'Comment', context),
                      _buildActionButton(Icons.share_outlined, 'Share', context),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.edit),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, BuildContext context) {
    return TextButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 20, color: Colors.grey[700]),
      label: Text(label, style: TextStyle(color: Colors.grey[700])),
    );
  }
}

class _MockPost {
  final String author;
  final String role;
  final String timeAgo;
  final String content;
  final bool hasImage;

  _MockPost({
    required this.author,
    required this.role,
    required this.timeAgo,
    required this.content,
    required this.hasImage,
  });
}

final List<_MockPost> _mockPosts = [
  _MockPost(
    author: 'Dr. Ramesh Kumar',
    role: 'Agricultural Scientist',
    timeAgo: '2h ago',
    content: 'Warning: High humidity causing fungal rot in cardamom! Make sure to ensure proper drainage and aeration in your fields. Apply appropriate fungicides if early signs appear.',
    hasImage: true,
  ),
  _MockPost(
    author: 'Suresh Menon',
    role: 'Farmer',
    timeAgo: '5h ago',
    content: 'Just successfully harvested my first batch of organic black pepper using the new compost method suggested here. The yield is amazing!',
    hasImage: false,
  ),
  _MockPost(
    author: 'Agro Extension Office',
    role: 'Official',
    timeAgo: '1d ago',
    content: 'New government subsidies available for drip irrigation systems. Visit the nearest panchayat office for more details before month-end.',
    hasImage: true,
  ),
];
