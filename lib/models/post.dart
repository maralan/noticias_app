class Post {
  final int id;
  final String title;
  final String content;
  final String excerpt;

  Post({
    required this.id,
    required this.title,
    required this.content,
    required this.excerpt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title']['rendered'],
      content: json['content']['rendered'],
      excerpt: json['excerpt']['rendered'],
    );
  }
}