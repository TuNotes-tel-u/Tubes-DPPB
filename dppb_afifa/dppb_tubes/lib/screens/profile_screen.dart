import 'package:flutter/material.dart';
import '../models/profile_model.dart';
import '../services/profile_service.dart';
import '../utils/notes_repository.dart';

// CRUD Profile (/api/v1/profiles): Lihat + pop-up Tambah/Edit & Hapus.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  static String currentAvatar = ''; // Sinkron foto ke profile_sheet.dart

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static ProfileModel? _preview; // Sementara saat API belum live
  ProfileModel? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _snack(String msg, [bool err = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: err ? Colors.red.shade700 : Colors.green.shade700,
      ));
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // READ: GET /api/v1/profiles
  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await ProfileService.getAll();
      _profile = list.isNotEmpty ? list.first : null;
    } catch (_) {
      _profile = _preview;
    }
    ProfileScreen.currentAvatar = _profile?.avatar ?? '';
    if (mounted) setState(() => _loading = false);
  }

  Widget _input(TextEditingController c, String label, IconData icon,
          {int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          maxLines: lines,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon),
            border: const OutlineInputBorder(),
          ),
        ),
      );

  // CREATE (POST) / UPDATE (PUT) via AlertDialog
  Future<void> _openForm() async {
    final edit = _profile != null;
    final bio = TextEditingController(text: _profile?.bio ?? '');
    final phone = TextEditingController(text: _profile?.phone ?? '');
    final addr = TextEditingController(text: _profile?.address ?? '');
    final av = TextEditingController(text: _profile?.avatar ?? '');
    DateTime? birth = DateTime.tryParse(_profile?.birthDate ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setDlg) => AlertDialog(
          title: Text(edit ? 'Edit Profil' : 'Tambah Profil'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _input(bio, 'Bio', Icons.info_outline, lines: 2),
              _input(phone, 'No. HP', Icons.phone_outlined),
              _input(addr, 'Alamat', Icons.location_on_outlined),
              InkWell(
                onTap: () async {
                  final p = await showDatePicker(
                    context: ctx,
                    initialDate: birth ?? DateTime(2005, 1, 1),
                    firstDate: DateTime(1950),
                    lastDate: DateTime.now(),
                  );
                  if (p != null) setDlg(() => birth = p);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Lahir',
                    prefixIcon: Icon(Icons.cake_outlined),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(birth != null ? _fmt(birth!) : 'Pilih tanggal'),
                ),
              ),
              const SizedBox(height: 10),
              _input(av, 'URL Foto (opsional)', Icons.image_outlined),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal')),
            ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(edit ? 'Simpan' : 'Tambah')),
          ],
        ),
      ),
    );
    if (ok != true) return;

    final data = ProfileModel(
      id: _profile?.id ?? 1,
      bio: bio.text.trim(),
      phone: phone.text.trim(),
      address: addr.text.trim(),
      avatar: av.text.trim(),
      birthDate: birth != null ? _fmt(birth!) : '',
    );

    try {
      _profile = edit
          ? await ProfileService.update(_profile!.id, data)
          : await ProfileService.create(data);
      _snack(edit ? 'Profil diperbarui!' : 'Profil ditambahkan!');
    } catch (_) {
      _preview = _profile = data;
      _snack(edit ? 'Diperbarui (preview)' : 'Ditambahkan (preview)');
    }
    ProfileScreen.currentAvatar = _profile?.avatar ?? '';
    setState(() {});
  }

  // DELETE: DELETE /api/v1/profiles/{id}
  Future<void> _delete() async {
    if (_profile == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Profil?'),
        content: const Text('Data detail profil kamu akan dihapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ProfileService.delete(_profile!.id);
      _snack('Profil berhasil dihapus!');
    } catch (_) {
      _preview = null;
      _snack('Dihapus (preview)');
    }
    ProfileScreen.currentAvatar = '';
    setState(() => _profile = null);
  }

  Widget _tile(IconData icon, String label, String val) => ListTile(
        leading: Icon(icon, color: const Color(0xFF2563EB)),
        title: Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(val.isNotEmpty ? val : 'Belum diisi',
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
      );

  @override
  Widget build(BuildContext context) {
    final user = NotesRepository.currentUser;
    final img = (_profile?.avatar ?? '').trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load)
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      child: img.isNotEmpty
                          ? ClipOval(
                              child: Image.network(img,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Color(0xFF2563EB))))
                          : const Icon(Icons.person,
                              size: 40, color: Color(0xFF2563EB)),
                    ),
                    const SizedBox(height: 10),
                    Text(user.name,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text(user.email,
                        style: const TextStyle(color: Color(0xFFDBEAFE))),
                  ]),
                ),
                const SizedBox(height: 14),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Column(children: [
                    _tile(Icons.info_outline, 'Bio', _profile?.bio ?? ''),
                    const Divider(height: 1),
                    _tile(Icons.phone_outlined, 'No. HP', _profile?.phone ?? ''),
                    const Divider(height: 1),
                    _tile(Icons.location_on_outlined, 'Alamat',
                        _profile?.address ?? ''),
                    const Divider(height: 1),
                    _tile(Icons.cake_outlined, 'Tanggal Lahir',
                        _profile?.birthDate ?? ''),
                  ]),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _openForm,
                  icon: Icon(_profile == null ? Icons.add : Icons.edit),
                  label: Text(_profile == null ? 'Tambah Profil' : 'Edit Profil'),
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46)),
                ),
                if (_profile != null) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    label: const Text('Hapus Profil',
                        style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
