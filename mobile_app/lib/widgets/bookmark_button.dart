import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/word_api.dart';
import '../state/notebook_provider.dart';
import '../state/search_provider.dart';

/// Deftere kaydet / defterden çıkar (yer imi simgesi).
class BookmarkButton extends StatefulWidget {
  const BookmarkButton({
    super.key,
    required this.word,
    required this.language,
    this.translation,
    required this.savedId,
    this.onChanged,
    this.color,
  });

  final String word;
  final String language;
  final String? translation;
  final int? savedId;
  final ValueChanged<int?>? onChanged;

  /// Koyu zeminli kartlarda simge rengi (ör. günün kelimesi).
  final Color? color;

  @override
  State<BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<BookmarkButton> {
  bool _busy = false;

  Future<void> _toggle() async {
    final notebook = context.read<NotebookProvider>();
    final search = context.read<SearchProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      int? newId;
      if (widget.savedId == null) {
        newId = await notebook.save(widget.word, widget.language, widget.translation);
        messenger.showSnackBar(SnackBar(content: Text('“${widget.word}” deftere kaydedildi')));
      } else {
        await notebook.unsave(widget.savedId!);
        messenger.showSnackBar(SnackBar(content: Text('“${widget.word}” defterden çıkarıldı')));
      }
      search.updateDailySaved(widget.word, newId);
      widget.onChanged?.call(newId);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = widget.savedId != null;
    return IconButton(
      tooltip: saved ? 'Defterden çıkar' : 'Deftere kaydet',
      onPressed: _busy ? null : _toggle,
      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border,
          color: widget.color ?? (saved ? Theme.of(context).colorScheme.secondary : null)),
    );
  }
}
