import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../services/oc_database.dart';
import '../theme/app_theme.dart';
import '../widgets/exported_image.dart';
import 'select_character_screen.dart';

class MyOcScreen extends StatefulWidget {
  const MyOcScreen({super.key});

  @override
  State<MyOcScreen> createState() => _MyOcScreenState();
}

class _MyOcScreenState extends State<MyOcScreen> {
  int _tabIndex = 0; // 0 = Creations, 1 = Favorites
  List<OcCharacter> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = _tabIndex == 0
        ? await OcDatabase.instance.getAllCharacters()
        : await OcDatabase.instance.getFavoriteCharacters();
    if (!mounted) return;
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  Future<void> _toggleFav(OcCharacter item) async {
    if (item.id == null) return;
    await OcDatabase.instance.toggleFavorite(item.id!, !item.isFavorite);
    await _load();
  }

  Future<void> _deleteItem(OcCharacter item) async {
    if (item.id == null) return;
    await OcDatabase.instance.deleteCharacter(item.id!);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_activity.png', fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.textDark,
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'My OC Album',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TabPill(
                          label: 'Creation',
                          selected: _tabIndex == 0,
                          onTap: () {
                            setState(() => _tabIndex = 0);
                            _load();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TabPill(
                          label: 'Favorite',
                          selected: _tabIndex == 1,
                          onTap: () {
                            setState(() => _tabIndex = 1);
                            _load();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryOrange,
                          ),
                        )
                      : _items.isEmpty
                          ? _buildEmptyState()
                          : GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.85,
                              ),
                              itemCount: _items.length,
                              itemBuilder: (_, idx) => _buildCard(_items[idx]),
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/img_my_oc_empty.png', height: 180),
            const SizedBox(height: 16),
            Text(
              _tabIndex == 0 ? 'No creations yet' : 'No favorites yet',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your own original character and save it to your album!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            CartoonButton(
              label: 'Explore Now',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SelectCharacterScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(OcCharacter item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder, width: 1.5),
        boxShadow: const [
          BoxShadow(color: AppColors.darkBorder, offset: Offset(2, 3)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: ExportedImage(path: item.imagePath, fit: BoxFit.contain),
          ),
          Container(
            color: AppColors.bgCream,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  icon: Icon(
                    item.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: item.isFavorite ? AppColors.danger : AppColors.textDark,
                    size: 20,
                  ),
                  onPressed: () => _toggleFav(item),
                ),
                IconButton(
                  icon: const Icon(Icons.share_rounded, size: 20),
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(files: [XFile(item.imagePath)]),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                    size: 20,
                  ),
                  onPressed: () => _deleteItem(item),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryOrange : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.darkBorder, width: 1.5),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
