// lib/pages/detail_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class DetailPage extends StatefulWidget {
  final int id;
  final String category;

  const DetailPage({super.key, required this.id, required this.category});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchDetail(widget.category, widget.id);
  }

  Future<void> _openWeb(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception("Tidak dapat membuka URL");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FutureBuilder(
        future: _future,
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const SizedBox();
          final data = snapshot.data as Map<String, dynamic>;
          return FloatingActionButton(
            onPressed: () => _openWeb(data["url"]),
            backgroundColor: Colors.deepPurpleAccent,
            child: const Icon(Icons.open_in_new, size: 28),
          );
        },
      ),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Terjadi kesalahan memuat detail"));
          }

          final data = snapshot.data as Map<String, dynamic>;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 260,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    widget.category.toUpperCase(),
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        data["image_url"] ?? "",
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: Colors.grey.shade300),
                      ),
                      Container(color: Colors.black.withOpacity(0.35)),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data["title"] ?? "",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Published: ${data["published_at"]?.substring(0, 10)}",
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        data["summary"] ?? "No description available",
                        style: GoogleFonts.poppins(fontSize: 15, height: 1.4),
                      ),
                      const SizedBox(height: 40),
                      Center(
                        child: Text(
                          "Tap tombol biru untuk membuka berita lengkap",
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
