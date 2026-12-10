import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/notebook_provider.dart';
import '../state/search_provider.dart';
import 'home_screen.dart';
import 'ipa_guide_screen.dart';
import 'notebook_screen.dart';
import 'settings_screen.dart';

/// Alt gezinme çubuğu: Ana sayfa, Defterim, Okunuş (rehber), Ayarlar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _notebookTab = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    // Günün kelimesi ve geçmiş paralel yüklenir (ilk kare çizildikten sonra).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchProvider>().loadDaily();
      context.read<NotebookProvider>().load();
    });
  }

  @override
  void dispose() {
    _notebookTab.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _index = index);
    if (index == 1) context.read<NotebookProvider>().load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              onShowGuide: () => _select(2),
              onShowHistory: () {
                _notebookTab.value = 1;
                _select(1);
              },
            ),
            NotebookScreen(tabRequest: _notebookTab),
            const IpaGuideScreen(),
            const SettingsScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Ana sayfa'),
            NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book), label: 'Defterim'),
            NavigationDestination(
                icon: Icon(Icons.record_voice_over_outlined),
                selectedIcon: Icon(Icons.record_voice_over),
                label: 'Okunuş'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Ayarlar'),
          ],
        ),
      );
}
