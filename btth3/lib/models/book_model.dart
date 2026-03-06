class Book {
  final String title;
  final String coverImage;
  final List<dynamic> authors; // Tác giả
  final String firstPublishYear; // Năm xuất bản

  Book({
    required this.title,
    required this.coverImage,
    required this.authors,
    required this.firstPublishYear,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: json['title'] ?? 'Không rõ tiêu đề',
      coverImage: json['cover_i'] != null
          ? 'https://covers.openlibrary.org/b/id/${json['cover_i']}-L.jpg'
          : '',
      // Sửa lỗi ở đây: Nếu 'author_name' là null, trả về một danh sách rỗng []
      authors: json['author_name'] ?? ['Không rõ tác giả'],
      firstPublishYear: json['first_publish_year']?.toString() ?? 'N/A',
    );
  }
}
