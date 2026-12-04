import 'package:flutter/material.dart';

import 'add_outfit_sheet.dart';
import 'database.dart';
import 'models.dart';
import 'outfit_view_page.dart';
import 'theme.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({
    super.key,
    required this.user,
    required this.onChangeStyle,
    required this.onLogout,
  });

  final User user;
  final VoidCallback onChangeStyle;
  final VoidCallback onLogout;

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  List<Outfit> _outfits = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await db.outfits(
      widget.user.id,
      category: widget.user.aesthetic,
    );

    if (mounted) {
      setState(() {
        _outfits = list;
        _loaded = true;
      });
    }
  }

  Future<void> _add() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => AddOutfitSheet(
        user: widget.user,
        category: widget.user.aesthetic!,
      ),
    );

    if (saved == true) {
      _load();
    }
  }

  Future<void> _open(Outfit outfit) async {
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OutfitViewPage(outfit: outfit),
      ),
    );

    if (deleted == true) {
      await db.deleteOutfit(widget.user.id, outfit.id);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mine = aestheticById(widget.user.aesthetic)!;
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onChangeStyle();
      },
      child: Scaffold(
        floatingActionButton: _outfits.isEmpty
            ? null
            : FloatingActionButton.extended(
          onPressed: _add,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Add outfit'),
        ),
        body: GlowBackground(
          color: Color(mine.color),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _header(mine, narrow),
                    ),

                    if (!_loaded)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_outfits.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyWardrobe(
                          aesthetic: mine,
                          onAdd: _add,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                            20, 4, 20, 120),
                        sliver: SliverToBoxAdapter(
                          child: _OutfitMasonry(
                            outfits: _outfits,
                            onTap: _open,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(Aesthetic mine, bool narrow) {
    final n = _outfits.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Tooltip(
                message: 'Change aesthetic',
                child: StylePill(
                  aesthetic: mine,
                  onTap: widget.onChangeStyle,
                  trailing: Icons.swap_horiz_rounded,
                ),
              ),
              const Spacer(),
              if (!narrow)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    widget.user.email,
                    style: const TextStyle(
                      color: Colors.white54,
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Log out',
                onPressed: widget.onLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Eyebrow(
            !_loaded
                ? ' '
                : n == 1
                ? '1 fit saved'
                : '$n fits saved',
            color: readable(Color(mine.color)),
          ),
          const SizedBox(height: 8),
          Text(
            'My Wardrobe',
            style: serif(narrow ? 42 : 54),
          ),
          const SizedBox(height: 8),
          Text(
            mine.vibe,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyWardrobe extends StatelessWidget {
  const _EmptyWardrobe({
    required this.aesthetic,
    required this.onAdd,
  });

  final Aesthetic aesthetic;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.checkroom_outlined,
              size: 65,
              color: Color(aesthetic.color),
            ),
            const SizedBox(height: 20),
            Text(
              'Your ${aesthetic.name} closet is empty',
              textAlign: TextAlign.center,
              style: serif(25),
            ),
            const SizedBox(height: 10),
            const Text(
              'Start building your wardrobe by adding '
                  'your first outfit.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 25),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add your first fit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutfitMasonry extends StatelessWidget {
  const _OutfitMasonry({
    required this.outfits,
    required this.onTap,
  });

  final List<Outfit> outfits;
  final void Function(Outfit) onTap;

  static const _ratios = [0.72, 0.9, 0.8, 0.66];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 500
            ? 2
            : constraints.maxWidth < 850
            ? 3
            : 4;

        final spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) /
                columns;

        final lists = List.generate(columns, (_) => <Outfit>[]);

        for (int i = 0; i < outfits.length; i++) {
          lists[i % columns].add(outfits[i]);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(columns, (column) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: column == columns - 1 ? 0 : spacing,
                ),
                child: Column(
                  children: lists[column].map((outfit) {
                    final index = outfits.indexOf(outfit);
                    final height = width / _ratios[
                    index % _ratios.length];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () => onTap(outfit),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            height: height,
                            width: double.infinity,
                            child: Image.memory(
                              outfit.image,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                              const ColoredBox(
                                color: Colors.black12,
                                child: Icon(Icons.image_not_supported),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
