import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// এখানে আপনার Supabase-এর Project URL এবং anon key বসান
const String supabaseUrl = 'https://rygrfehfpvwmltfndppc.supabase.co';
const String supabaseAnonKey = 'sb_publishable_kbN3RxvHP-_XYAHRL4Pbow_af1zSzFV';

void main() {
  runApp(const KobitaApp());
}

class KobitaApp extends StatelessWidget {
  const KobitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'কবিতা ও গল্প',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PoemListPage(),
    );
  }
}

class PoemListPage extends StatefulWidget {
  const PoemListPage({super.key});

  @override
  State<PoemListPage> createState() => _PoemListPageState();
}

class _PoemListPageState extends State<PoemListPage> {
  List<dynamic> poems = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchPoems();
  }

  Future<void> fetchPoems() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final url = Uri.parse('$supabaseUrl/rest/v1/poems?select=*');
      final response = await http.get(
        url,
        headers: {
          'apikey': supabaseAnonKey,
          'Authorization': 'Bearer $supabaseAnonKey',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          poems = json.decode(utf8.decode(response.bodyBytes));
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'ডেটা লোড হয়নি (Code: ${response.statusCode})';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'ইন্টারনেট বা URL চেক করুন: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('কবিতা ও গল্প'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchPoems,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(errorMessage!)))
              : poems.isEmpty
                  ? const Center(child: Text('poems টেবিলে এখনো কোনো লেখা নেই।'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: poems.length,
                      itemBuilder: (context, index) {
                        final item = poems[index];
                        final title = item['title']?.toString() ?? 'শিরোনামহীন';
                        final poet = item['poet_name']?.toString() ?? 'অজ্ঞাত';
                        final category = item['category']?.toString() ?? '';
                        final content = item['content']?.toString() ?? '';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(category.isNotEmpty ? '$poet • $category' : poet),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PoemDetailPage(
                                    title: title,
                                    poet: poet,
                                    category: category,
                                    content: content,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}

class PoemDetailPage extends StatelessWidget {
  final String title;
  final String poet;
  final String category;
  final String content;

  const PoemDetailPage({
    super.key,
    required this.title,
    required this.poet,
    required this.category,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              poet,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.teal),
            ),
            if (category.isNotEmpty) ...[
              const SizedBox(height: 4),
              Chip(label: Text(category)),
            ],
            const Divider(height: 28),
            Text(
              content,
              style: const TextStyle(fontSize: 18, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }
}
