import 'dart:convert';
import 'package:flutter/material.dart';
import 'app_session.dart';

class CommentsSheet extends StatefulWidget {
  final int episode;
  const CommentsSheet({super.key, required this.episode});

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  List<Map<String, dynamic>> _comments = [];
  bool _loading = true;
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    final data = await CommentService.getComments(widget.episode);
    if (!mounted) return;
    setState(() {
      _comments = data;
      _loading = false;
    });
  }

  Future<void> _sendComment() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    if (!AppSession.loggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login dulu untuk berkomentar')),
      );
      return;
    }
    setState(() => _sending = true);
    await CommentService.addComment(episode: widget.episode, comment: text);
    _ctrl.clear();
    await _loadComments();
    if (!mounted) return;
    setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final line = Colors.black.withValues(alpha: 0.35);

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFD7E7F0),
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.40,
          minChildSize: 0.25,
          maxChildSize: 0.75,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
              child: Column(
                children: [
                  // drag handle
                  Container(
                    width: 70, height: 6,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // comment list
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _comments.isEmpty
                            ? const Center(child: Text('Belum ada komentar'))
                            : ListView.separated(
                                controller: scrollController,
                                itemCount: _comments.length,
                                separatorBuilder: (ctx, idx) =>
                                    Divider(color: line, height: 22),
                                itemBuilder: (_, i) {
                                  final name = _comments[i]['username'] as String? ?? 'Anonim';
                                  final msg  = _comments[i]['comment']  as String? ?? '';
                                  final photo = _comments[i]['photo_url'] as String?;
                                  return _CommentTile(name: name, msg: msg, photoBase64: photo);
                                },
                              ),
                  ),
                  const SizedBox(height: 8),
                  // input row
                  Row(
                    children: [
                      // current user avatar
                      _CurrentUserAvatar(),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          decoration: InputDecoration(
                            hintText: AppSession.loggedIn
                                ? 'Tulis komentar...'
                                : 'Login untuk berkomentar',
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          enabled: AppSession.loggedIn,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _sending ? null : _sendComment,
                        icon: _sending
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Single comment tile ────────────────────────────────────────────────────
class _CommentTile extends StatelessWidget {
  final String name;
  final String msg;
  final String? photoBase64;
  const _CommentTile({required this.name, required this.msg, this.photoBase64});

  @override
  Widget build(BuildContext context) {
    final image = (photoBase64 != null && photoBase64!.isNotEmpty)
        ? MemoryImage(base64Decode(photoBase64!))
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.blueGrey.shade200,
          backgroundImage: image,
          child: image == null
              ? Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 2),
              Text(msg, style: const TextStyle(fontSize: 13, height: 1.2)),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Current user avatar (shown next to input) ─────────────────────────────
class _CurrentUserAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final photo = null;
    final name  = AppSession.activeUserName ?? '';
    final image = (photo != null && photo.isNotEmpty)
        ? MemoryImage(base64Decode(photo))
        : null;

    return CircleAvatar(
      radius: 18,
      backgroundColor: Colors.blueGrey.shade200,
      backgroundImage: image,
      child: image == null
          ? Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))
          : null,
    );
  }
}
