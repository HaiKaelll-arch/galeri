import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:galeri_media_premiumm/core/theme/app_theme.dart';
import 'package:galeri_media_premiumm/features/media/domain/entities/media_item.dart';
import 'package:galeri_media_premiumm/shared/widgets/widgets.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme(null),
      home: Scaffold(body: child),
    );
  }

  group('Reusable Widgets Tests', () {
    testWidgets('GaleriAppBar renders correctly', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const GaleriAppBar(title: 'Test Title'),
        ),
      );
      expect(find.text('Test Title'), findsOneWidget);
    });

    testWidgets('GaleriSearchBar updates on input', (tester) async {
      String query = '';
      await tester.pumpWidget(
        buildTestableWidget(
          GaleriSearchBar(
            onChanged: (q) => query = q,
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Kucing');
      expect(query, 'Kucing');
    });

    testWidgets('FavoriteButton toggles state', (tester) async {
      bool isFav = false;
      await tester.pumpWidget(
        buildTestableWidget(
          FavoriteButton(
            isFavorite: isFav,
            onToggle: (val) => isFav = val,
          ),
        ),
      );

      await tester.tap(find.byType(FavoriteButton));
      await tester.pumpAndSettle();
      expect(isFav, isTrue);
    });

    testWidgets('GaleriEmptyState renders title and action', (tester) async {
      bool actionTapped = false;
      await tester.pumpWidget(
        buildTestableWidget(
          GaleriEmptyState(
            icon: Icons.image_not_supported,
            title: 'Tidak Ada Foto',
            subtitle: 'Foto akan muncul di sini',
            actionLabel: 'Tambah',
            onAction: () => actionTapped = true,
          ),
        ),
      );

      expect(find.text('Tidak Ada Foto'), findsOneWidget);
      expect(find.text('Foto akan muncul di sini'), findsOneWidget);

      await tester.tap(find.text('Tambah'));
      expect(actionTapped, isTrue);
    });

    testWidgets('GaleriErrorState renders error message and retry button', (tester) async {
      bool retried = false;
      await tester.pumpWidget(
        buildTestableWidget(
          GaleriErrorState(
            message: 'Gagal memuat data',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Gagal memuat data'), findsOneWidget);
      await tester.tap(find.text('Coba Lagi'));
      expect(retried, isTrue);
    });

    testWidgets('PhotoCard renders photo item', (tester) async {
      final now = DateTime.now();
      final item = MediaItem(
        id: '1',
        filePath: '/tmp/test.jpg',
        fileName: 'test.jpg',
        mediaType: MediaType.photo,
        mimeType: 'image/jpeg',
        fileSize: 1024,
        width: 100,
        height: 100,
        createdAt: now,
        updatedAt: now,
        isFavorite: true,
      );

      await tester.pumpWidget(
        buildTestableWidget(
          PhotoCard(item: item),
        ),
      );

      expect(find.byType(PhotoCard), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });
  });
}
