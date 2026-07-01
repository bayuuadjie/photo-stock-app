import 'package:flutter/material.dart';

void main() {
  runApp(const StockPhotoApp());
}

class StockPhotoApp extends StatelessWidget {
  const StockPhotoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PixelStock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2F6FED),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F7FB),
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const CatalogPage(),
    );
  }
}

// ---------------------------------------------------------------------------
// MODEL
// ---------------------------------------------------------------------------

class PhotoItem {
  final String title;
  final String description;
  final String imageUrl;
  final String author;
  final double price;
  final String category;
  final List<String> tags;
  final int downloads;

  const PhotoItem({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.author,
    required this.price,
    required this.category,
    required this.tags,
    required this.downloads,
  });
}

// Jenis layout yang bisa dipilih lewat tombol "ubah layout"
enum LayoutMode { gridSmall, gridLarge, list }

// ---------------------------------------------------------------------------
// DATA DUMMY
// ---------------------------------------------------------------------------

final List<String> _categories = [
  'Semua',
  'Alam',
  'Kota',
  'Kuliner',
  'Teknologi',
  'Orang',
  'Hewan',
];

final List<PhotoItem> _allPhotos = List.generate(20, (i) {
  final categories = ['Alam', 'Kota', 'Kuliner', 'Teknologi', 'Orang', 'Hewan'];
  final cat = categories[i % categories.length];
  return PhotoItem(
    title: '$cat Premium Stock #${i + 1}',
    description:
        'Foto beresolusi tinggi bertema $cat, cocok untuk kebutuhan '
        'komersial, materi pemasaran, presentasi, maupun konten digital. '
        'Lisensi bebas royalti untuk sekali pembelian.',
    imageUrl: 'https://picsum.photos/seed/stock$i/800/900',
    author: 'Kreator ${(i % 7) + 1}',
    price: 5.0 + (i % 5) * 3.5,
    category: cat,
    tags: [cat.toLowerCase(), 'stock', 'hd', 'premium'],
    downloads: 100 + i * 37,
  );
});

// ---------------------------------------------------------------------------
// HALAMAN UTAMA (CATALOG)
// ---------------------------------------------------------------------------

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  LayoutMode _layoutMode = LayoutMode.gridSmall;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  List<PhotoItem> get _filteredPhotos {
    return _allPhotos.where((p) {
      final matchCategory =
          _selectedCategory == 'Semua' || p.category == _selectedCategory;
      final matchSearch = _searchQuery.isEmpty ||
          p.title.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchCategory && matchSearch;
    }).toList();
  }

  void _toggleLayout() {
    setState(() {
      switch (_layoutMode) {
        case LayoutMode.gridSmall:
          _layoutMode = LayoutMode.gridLarge;
          break;
        case LayoutMode.gridLarge:
          _layoutMode = LayoutMode.list;
          break;
        case LayoutMode.list:
          _layoutMode = LayoutMode.gridSmall;
          break;
      }
    });
  }

  IconData get _layoutIcon {
    switch (_layoutMode) {
      case LayoutMode.gridSmall:
        return Icons.grid_view_rounded;
      case LayoutMode.gridLarge:
        return Icons.window_rounded;
      case LayoutMode.list:
        return Icons.view_agenda_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = _filteredPhotos;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ---------- APP BAR ----------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F6FED),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.photo_camera_rounded,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'PixelStock',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    // Tombol ubah layout
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _toggleLayout,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Icon(_layoutIcon,
                              size: 22, color: const Color(0xFF2F6FED)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ---------- SEARCH BAR ----------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: const InputDecoration(
                      hintText: 'Cari foto, ilustrasi, vektor...',
                      hintStyle: TextStyle(color: Colors.black38),
                      prefixIcon:
                          Icon(Icons.search_rounded, color: Colors.black45),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                    ),
                  ),
                ),
              ),
            ),

            // ---------- KATEGORI ----------
            SliverToBoxAdapter(
              child: SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      showCheckmark: false,
                      selectedColor: const Color(0xFF2F6FED),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: selected
                              ? Colors.transparent
                              : Colors.black12,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 14)),

            // ---------- KONTEN (LIST / GRID) ----------
            if (photos.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'Tidak ada foto ditemukan',
                    style: TextStyle(color: Colors.black45),
                  ),
                ),
              )
            else if (_layoutMode == LayoutMode.list)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _PhotoListTile(item: photos[index]),
                    childCount: photos.length,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                        _layoutMode == LayoutMode.gridSmall ? 2 : 3,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio:
                        _layoutMode == LayoutMode.gridSmall ? 0.68 : 0.62,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _PhotoGridCard(item: photos[index]),
                    childCount: photos.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// KOMPONEN GAMBAR DENGAN FALLBACK
// ---------------------------------------------------------------------------

class _NetImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const _NetImage({required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: const Color(0xFFE9ECF3),
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFFE9ECF3),
        child: const Icon(Icons.image_not_supported_rounded,
            color: Colors.black26),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// KARTU GRID (gaya stock photo, harga + tombol favorit)
// ---------------------------------------------------------------------------

class _PhotoGridCard extends StatelessWidget {
  final PhotoItem item;

  const _PhotoGridCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openDetail(context, item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: item.imageUrl,
                    child: _NetImage(url: item.imageUrl),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border_rounded,
                          size: 16, color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.author,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Colors.black45,
                        ),
                      ),
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2F6FED),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAMPILAN LIST (baris memanjang)
// ---------------------------------------------------------------------------

class _PhotoListTile extends StatelessWidget {
  final PhotoItem item;

  const _PhotoListTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openDetail(context, item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Hero(
                tag: item.imageUrl,
                child: SizedBox(
                  width: 90,
                  height: 90,
                  child: _NetImage(url: item.imageUrl),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.download_rounded,
                          size: 14, color: Colors.black38),
                      const SizedBox(width: 4),
                      Text(
                        '${item.downloads}',
                        style: const TextStyle(
                            fontSize: 11, color: Colors.black45),
                      ),
                      const Spacer(),
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2F6FED),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Navigasi ke halaman detail dengan transisi halus
void _openDetail(BuildContext context, PhotoItem item) {
  Navigator.push(
    context,
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, animation, secondaryAnimation) =>
          DetailPage(item: item),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: animation.drive(tween),
            child: child,
          ),
        );
      },
    ),
  );
}

// ---------------------------------------------------------------------------
// HALAMAN DETAIL
// ---------------------------------------------------------------------------

class DetailPage extends StatefulWidget {
  final PhotoItem item;

  const DetailPage({super.key, required this.item});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: CustomScrollView(
        slivers: [
          // ---------- GAMBAR BESAR ----------
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: const Color(0xFFF6F7FB),
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.35),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.35),
                  child: IconButton(
                    icon: Icon(
                      _isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: _isFavorite ? Colors.redAccent : Colors.white,
                    ),
                    onPressed: () =>
                        setState(() => _isFavorite = !_isFavorite),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: item.imageUrl,
                child: _NetImage(url: item.imageUrl),
              ),
            ),
          ),

          // ---------- KONTEN DETAIL ----------
          SliverToBoxAdapter(
            child: Container(
              transform: Matrix4.translationValues(0, -24, 0),
              decoration: const BoxDecoration(
                color: Color(0xFFF6F7FB),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul & kategori
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor:
                            const Color(0xFF2F6FED).withOpacity(0.15),
                        child: const Icon(Icons.person_rounded,
                            size: 16, color: Color(0xFF2F6FED)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.author,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Text(
                          item.category,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Statistik ringkas
                  Row(
                    children: [
                      _StatChip(
                          icon: Icons.download_rounded,
                          label: '${item.downloads} unduhan'),
                      const SizedBox(width: 10),
                      const _StatChip(
                          icon: Icons.high_quality_rounded, label: '4K UHD'),
                      const SizedBox(width: 10),
                      const _StatChip(
                          icon: Icons.verified_rounded, label: 'Lisensi'),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'Keterangan',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.6,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 18),
                  const Text(
                    'Tag',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: item.tags
                        .map(
                          (tag) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Text(
                              '#$tag',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54),
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 100), // ruang untuk tombol bawah
                ],
              ),
            ),
          ),
        ],
      ),

      // ---------- TOMBOL BELI (SELALU DI BAWAH) ----------
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Harga',
                    style: TextStyle(fontSize: 11, color: Colors.black45),
                  ),
                  Text(
                    '\$${item.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2F6FED),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('"${item.title}" ditambahkan ke keranjang'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: const Color(0xFF2F6FED),
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart_rounded, size: 20),
                  label: const Text(
                    'Beli Sekarang',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FED),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Chip statistik kecil di halaman detail
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF2F6FED)),
          const SizedBox(width: 5),
          Text(label,
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}