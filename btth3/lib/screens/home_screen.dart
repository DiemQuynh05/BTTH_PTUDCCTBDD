import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book_model.dart';
import 'detail_screen.dart';
import '../widgets/book_searcg_delegate.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Book>> _futureBooks;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _futureBooks = _apiService.fetchBooks();
  }

  void _retry() {
    setState(() {
      _futureBooks = _apiService.fetchBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Cỡ chữ nhỏ lại theo yêu cầu
        title: Text(
          "TH3 - [Nguyễn Thị Diễm Quỳnh] - [2351160544]",
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: BookSearchDelegate(_apiService),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Book>>(
        future: _futureBooks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Có lỗi xảy ra, vui lòng kiểm tra mạng!"),
                  SizedBox(height: 10),
                  ElevatedButton(onPressed: _retry, child: Text("Thử lại")),
                ],
              ),
            );
          }

          // Thay thế đoạn ListView cũ bằng đoạn này:
          return GridView.builder(
            padding: EdgeInsets.all(10),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Chia làm 2 cột
              childAspectRatio:
                  0.7, // Tỉ lệ khung hình (điều chỉnh độ cao/rộng)
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final book = snapshot.data![index];
              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        child: Image.network(
                          book.coverImage,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) =>
                              Icon(Icons.book, size: 50),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    // Nút xem chi tiết
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(book: book),
                          ),
                        );
                      },
                      child: Text("Xem chi tiết"),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
