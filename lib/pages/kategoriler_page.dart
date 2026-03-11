import 'package:flutter/material.dart';
import '../models/kategori_dto.dart';
import '../services/kategori_service.dart';

class KategorilerPage extends StatefulWidget {
  const KategorilerPage({super.key});

  @override
  State<KategorilerPage> createState() => _KategorilerPageState();
}

class _KategorilerPageState extends State<KategorilerPage> {
  final _service = KategoriService();
  late Future<List<KategoriDto>> _kategoriler;

  @override
  void initState() {
    super.initState();
    _kategoriler = _service.getAll();
  }

  void _load() {
    if (mounted) setState(() { _kategoriler = _service.getAll(); });
  }

  Future<void> _showForm({KategoriDto? kategori}) async {
    final adCtrl = TextEditingController(text: kategori?.ad ?? '');
    final aciklamaCtrl = TextEditingController(text: kategori?.aciklama ?? '');

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(kategori == null ? 'Yeni Kategori' : 'Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: adCtrl,
                decoration: const InputDecoration(labelText: 'Ad *'),
                autofocus: true,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: aciklamaCtrl,
                decoration: const InputDecoration(labelText: 'Açıklama'),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Kaydet')),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;

      final ad = adCtrl.text.trim();
      if (ad.isEmpty) return;
      final aciklama = aciklamaCtrl.text.trim().isEmpty ? null : aciklamaCtrl.text.trim();

      try {
        if (kategori == null) {
          await _service.create(ad, aciklama);
        } else {
          await _service.update(kategori.id, ad, aciklama);
        }
        if (!mounted) return;
        _load();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    } finally {
      adCtrl.dispose();
      aciklamaCtrl.dispose();
    }
  }

  Future<void> _delete(KategoriDto kategori) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sil'),
        content: Text('"${kategori.ad}" silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    try {
      await _service.delete(kategori.id);
      if (!mounted) return;
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategoriler'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        tooltip: 'Ekle',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<KategoriDto>>(
        future: _kategoriler,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          }
          final list = snapshot.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Henüz kategori yok.'));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final k = list[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${k.id}')),
                title: Text(k.ad),
                subtitle: k.aciklama != null ? Text(k.aciklama!) : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      tooltip: 'Düzenle',
                      onPressed: () => _showForm(kategori: k),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Sil',
                      onPressed: () => _delete(k),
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
