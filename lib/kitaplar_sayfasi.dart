import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KitaplarSayfasi extends StatefulWidget {
  const KitaplarSayfasi({super.key});

  @override
  State<KitaplarSayfasi> createState() => _KitaplarSayfasiState();
}

class _KitaplarSayfasiState extends State<KitaplarSayfasi> {
  List<String> kitaplar = [];
  final TextEditingController _kitapController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _kitaplariYukle();
  }

  Future<void> _kitaplariYukle() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      kitaplar = prefs.getStringList('kitaplar') ?? [];
    });
  }

  Future<void> _kitapEkle() async {
    if (_kitapController.text.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        kitaplar.add(_kitapController.text);
        _kitapController.clear();
      });
      await prefs.setStringList('kitaplar', kitaplar);
    }
  }

  Future<void> _kitapSil(int index) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      kitaplar.removeAt(index);
    });
    await prefs.setStringList('kitaplar', kitaplar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitaplığım'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _kitapController,
                    decoration: const InputDecoration(
                      hintText: 'Kitap adı girin...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _kitapEkle,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: kitaplar.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(kitaplar[index]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _kitapSil(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
