class AlbumCategorizer {
  static const Map<String, List<String>> _categoryKeywords = {
    'hewan': ['kucing', 'anjing', 'burung', 'ikan', 'hewan', 'binatang', 'pet', 'animal', 'cat', 'dog'],
    'orang': ['orang', 'manusia', 'teman', 'keluarga', 'saya', 'people', 'person', 'family', 'friend'],
    'pemandangan': ['pemandangan', 'gunung', 'pantai', 'laut', 'hutan', 'alam', 'landscape', 'nature', 'mountain', 'beach'],
    'jalanan': ['jalanan', 'jalan', 'kota', 'gedung', 'mobil', 'motor', 'street', 'city', 'building', 'car'],
    'makanan': ['makanan', 'minuman', 'kue', 'roti', 'kopi', 'food', 'drink', 'cake', 'coffee', 'meal'],
  };

  /// Returns true if the media (based on description and filename) matches the given album name.
  static bool matchesAlbum(String albumName, String fileName, String description) {
    final aName = albumName.trim().toLowerCase();
    final fName = fileName.toLowerCase();
    final desc = description.toLowerCase();

    // 1. Exact match in name or description
    if (fName.contains(aName) || desc.contains(aName)) {
      return true;
    }

    // 2. Keyword matching for predefined smart categories
    // Find if the album name matches any of our predefined categories
    for (final entry in _categoryKeywords.entries) {
      if (aName.contains(entry.key) || entry.key.contains(aName)) {
        // Check if any keyword of this category exists in the media
        for (final keyword in entry.value) {
          if (fName.contains(keyword) || desc.contains(keyword)) {
            return true;
          }
        }
      }
    }

    return false;
  }
}
