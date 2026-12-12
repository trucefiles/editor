import 'package:flutter_test/flutter_test.dart';
import 'package:truce_core/truce_core.dart';
import 'package:truce_editor/files/home/home_settings.dart';

void main() {
  test('reads back what it writes', () {
    final settings = HomeSettings(
      recentCount: 100,
      recentDays: 10,
      order: FileOrder.name,
      view: FileView.list,
      uneditedLeftOut: {FolderId('local', 'a'), FolderId('syncthing', 'b')},
    );

    expect(HomeSettings.fromJson(settings.toJson()), settings);
  });

  group('files not edited in the app (e.g. pictures)', () {
    const camera = FolderId('local', 'camera');
    const notes = FolderId('local', 'notes');

    test('show in Recently edited for every folder by default, also in '
        'settings written before', () {
      expect(HomeSettings.standard.showsUneditedOf(camera), isTrue);
      expect(
        HomeSettings.fromJson({
          'recentCount': 50,
          'order': 'time',
          'view': 'cards',
          'uneditedInRecent': false,
        })!.showsUneditedOf(camera),
        isTrue,
      );
    });

    test('stay out for a folder switched off, and show again once it is '
        'switched on or forgotten', () {
      final off = HomeSettings.standard.withUneditedOf(camera, shown: false);

      expect(off.showsUneditedOf(camera), isFalse);
      expect(off.showsUneditedOf(notes), isTrue);
      expect(off.withUneditedOf(camera, shown: true), HomeSettings.standard);
      expect(off.forgetting(camera), HomeSettings.standard);
      expect(
        off.copyWith(view: FileView.list).showsUneditedOf(camera),
        isFalse,
      );
      expect(off.withRecentDays(5).showsUneditedOf(camera), isFalse);
    });

    test('drops folders it cannot read', () {
      final json = {
        ...HomeSettings.standard.toJson(),
        'uneditedLeftOut': [
          ['local', 'camera'],
          ['Bad id', 'x'],
          'not a folder',
        ],
      };

      expect(HomeSettings.fromJson(json)!.uneditedLeftOut, {camera});
    });
  });

  test('reads nothing from a count the user cannot pick or an unknown '
      'order', () {
    final json = HomeSettings.standard.toJson();

    expect(HomeSettings.fromJson({...json, 'recentCount': 7}), isNull);
    expect(HomeSettings.fromJson({...json, 'recentDays': 7}), isNull);
    expect(HomeSettings.fromJson({...json, 'order': 'size'}), isNull);
    expect(HomeSettings.fromJson('not settings'), isNull);
  });

  test('reads settings written before the age limit, with none', () {
    expect(
      HomeSettings.fromJson({
        'recentCount': 20,
        'order': 'time',
        'view': 'cards',
      }),
      HomeSettings.standard.copyWith(recentCount: 20),
    );
  });

  test('changes the age limit, and keeps it on other changes', () {
    final limited = HomeSettings.standard.withRecentDays(5);

    expect(limited.recentDays, 5);
    expect(limited.copyWith(view: FileView.list).recentDays, 5);
    expect(limited.withRecentDays(null).recentDays, isNull);
  });

  test('shows the last 50 documents of any age by default', () {
    expect(HomeSettings.standard.recentCount, 50);
    expect(HomeSettings.standard.recentDays, isNull);
  });

  test('recently edited reaches back as far as its age limit', () {
    final now = DateTime(2026, 11, 4, 12);
    expect(HomeSettings.standard.recentSince(now), isNull);
    expect(
      HomeSettings.standard.withRecentDays(5).recentSince(now),
      DateTime(2026, 10, 30, 12),
    );
  });
}
