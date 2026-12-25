import 'dart:async';

import 'package:flutter/material.dart';

import '../models/tunotes_models.dart';
import '../services/api_client.dart';
import '../services/course_entry_service.dart';
import '../services/notes_ai_service.dart';
import '../services/study_list_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_error.dart';
import '../utils/notifier.dart';
import '../widgets/form_fields.dart';
import '../widgets/load_state.dart';

class _Message {
  final String text;
  final bool isUser;

  /// Pertanyaan yang dijawab, dipakai untuk judul saat jawaban disimpan.
  final String? question;

  const _Message(this.text, {required this.isUser, this.question});
}

/// Tanya jawab dan ringkasan dari satu catatan kuliah.
class NotesAiScreen extends StatefulWidget {
  /// Terisi kalau dibuka dari halaman detail catatan.
  final EntryDetailArgs? initialNote;

  const NotesAiScreen({super.key, this.initialNote});

  @override
  State<NotesAiScreen> createState() => _NotesAiScreenState();
}

class _NotesAiScreenState extends State<NotesAiScreen> {
  final _questionController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_Message> _messages = [];
  List<CourseItem>? _courses;
  List<CourseEntry> _notes = [];
  int? _courseId;
  CourseEntry? _note;
  bool _isLoadingNotes = false;
  bool _isAnswering = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _courseId = widget.initialNote?.course.id;
    _loadCourses();
  }

  @override
  void dispose() {
    _questionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    try {
      final courses = await StudyListService.fetchCourses();
      if (!mounted) return;
      setState(() => _courses = courses);
      if (_courseId != null) {
        await _loadNotes(_courseId!, noteId: widget.initialNote?.entry.id);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
      handleApiError(context, e);
    }
  }

  void _retry() {
    setState(() => _errorMessage = null);
    _loadCourses();
  }

  Future<void> _loadNotes(int courseId, {int? noteId}) async {
    setState(() {
      _courseId = courseId;
      _note = null;
      _notes = [];
      _messages.clear();
      _isLoadingNotes = true;
    });
    try {
      final notes = await CourseEntryService.fetchEntries(
        courseId,
        isHomework:
            widget.initialNote?.entry.isHomework == true &&
            widget.initialNote?.course.id == courseId,
      );
      // Abaikan kalau pengguna sudah pindah ke mata kuliah lain
      if (!mounted || _courseId != courseId) return;
      setState(() {
        _notes = notes;
        _note = notes.where((n) => n.id == noteId).firstOrNull;
      });
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    } finally {
      if (mounted && _courseId == courseId) {
        setState(() => _isLoadingNotes = false);
      }
    }
  }

  void _selectNote(CourseEntry? note) => setState(() {
    _note = note;
    _messages.clear();
  });

  Future<void> _ask(String text) async {
    final question = text.trim();
    final note = _note;
    if (question.isEmpty || _isAnswering) return;
    if (note == null) {
      showAppSnackBar(context, 'Pilih catatan dulu.', backgroundColor: kError);
      return;
    }

    _questionController.clear();
    setState(() {
      _messages.add(_Message(question, isUser: true));
      _isAnswering = true;
    });
    try {
      final answer = await NotesAiService.ask(note, question);
      if (!mounted) return;
      if (_note == note) {
        setState(
          () => _messages.add(
            _Message(answer, isUser: false, question: question),
          ),
        );
        _scrollToBottom();
      }
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    } finally {
      if (mounted) setState(() => _isAnswering = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  /// Simpan jawaban sebagai catatan baru di mata kuliah yang sama.
  Future<void> _saveAnswer(_Message message) async {
    final title = '${message.question} - ${_note!.title}';
    try {
      final saved = await CourseEntryService.addEntry(
        _courseId!,
        CourseEntry(
          title: title.length > 150 ? title.substring(0, 150) : title,
          content: message.text,
          date: DateTime.now(),
          isHomework: false,
        ),
      );
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Disimpan sebagai catatan "${saved.title}".',
        backgroundColor: kSuccess,
      );
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Notes AI'),
        centerTitle: true,
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _courses == null
            ? LoadingOrError(errorMessage: _errorMessage, onRetry: _retry)
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length + 1,
                      itemBuilder: (context, index) => index == 0
                          ? _buildPicker()
                          : _buildMessage(_messages[index - 1]),
                    ),
                  ),
                  _buildInput(),
                ],
              ),
      ),
    );
  }

  Widget _buildPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        DropdownButtonFormField<int>(
          initialValue: _courseId,
          isExpanded: true,
          decoration: appInputDecoration(
            label: 'Mata kuliah',
            icon: Icons.menu_book_rounded,
          ),
          items: [
            for (final course in _courses!)
              DropdownMenuItem(
                value: course.id,
                child: Text(course.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => _loadNotes(id!),
        ),
        DropdownButtonFormField<CourseEntry>(
          // Key baru supaya pilihan lama hilang saat mata kuliah diganti
          key: ValueKey('$_courseId-${_notes.length}'),
          initialValue: _note,
          isExpanded: true,
          decoration: appInputDecoration(
            label: _isLoadingNotes
                ? 'Memuat catatan...'
                : _courseId != null && _notes.isEmpty
                ? 'Belum ada catatan'
                : 'Catatan',
            icon: Icons.description_outlined,
          ),
          items: [
            for (final note in _notes)
              DropdownMenuItem(
                value: note,
                child: Text(note.title, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: _selectNote,
        ),
        if (_note != null)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final prompt in const [
                NotesAiService.summarize,
                NotesAiService.keyPoints,
                NotesAiService.makeQuiz,
              ])
                ActionChip(label: Text(prompt), onPressed: () => _ask(prompt)),
            ],
          )
        else
          const EmptyMessage(
            icon: Icons.smart_toy_rounded,
            title: 'Pilih catatan',
            message: 'Setelah itu catatan bisa diringkas atau ditanya.',
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildMessage(_Message message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        margin: EdgeInsets.only(
          bottom: 12,
          left: message.isUser ? 48 : 0,
          right: message.isUser ? 0 : 24,
        ),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: message.isUser ? kPrimary : kSurface,
          borderRadius: BorderRadius.circular(14),
          border: message.isUser ? null : Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                height: 1.5,
                color: message.isUser ? kOnPrimary : kTextPrimary,
              ),
            ),
            if (!message.isUser &&
                message.text != NotesAiService.notFound &&
                message.text != NotesAiService.emptyNote)
              TextButton.icon(
                onPressed: () => _saveAnswer(message),
                icon: const Icon(Icons.save_alt_rounded, size: 18),
                label: const Text('Simpan sebagai catatan'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      color: kSurface,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _questionController,
              textInputAction: TextInputAction.send,
              onSubmitted: _ask,
              decoration: const InputDecoration(
                hintText: 'Tanya isi catatan',
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Kirim',
            color: kPrimary,
            onPressed: _isAnswering
                ? null
                : () => _ask(_questionController.text),
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}
