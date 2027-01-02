import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IconHelper rich catalog & mappings', () {
    test('maps primary Indonesian everyday icons to vibrant emojis', () {
      expect(IconHelper.getSpec('restaurant').emoji, '🍽️');
      expect(IconHelper.getSpec('ice_cream').emoji, '🍦');
      expect(IconHelper.getSpec('parking').emoji, '🅿️');
      expect(IconHelper.getSpec('local_gas_station').emoji, '⛽');
    });

    test('suggestForName matches common Indonesian category names', () {
      expect(IconHelper.suggestForName('Makan & Minum')?.key, 'restaurant');
      expect(IconHelper.suggestForName('Jajan Sore')?.key, 'ice_cream');
      expect(IconHelper.suggestForName('Parkir Mall')?.key, 'parking');
      expect(
        IconHelper.suggestForName('Isi Bensin Pertamax')?.key,
        'local_gas_station',
      );
      expect(IconHelper.suggestForName('Ngopi')?.key, 'local_cafe');
      expect(IconHelper.suggestForName('Gaji Bulanan')?.key, 'work');
      expect(IconHelper.suggestForName('Bayar Tol')?.key, 'toll');
      // Hindari false-positive keyword pendek seperti "tol" pada "Botol".
      expect(IconHelper.suggestForName('Botol'), isNull);
    });

    test(
      'resolveSpec respects explicit icon choices and infers only generic/missing ones',
      () {
        // Pilihan eksplisit tidak boleh ditimpa oleh nama kategori.
        expect(
          IconHelper.resolveSpec(
            iconName: 'local_cafe',
            categoryName: 'Jajan',
          ).key,
          'local_cafe',
        );
        // Generik atau kosong memakai auto-suggest nama.
        expect(
          IconHelper.resolveSpec(
            iconName: 'category',
            categoryName: 'Parkir Motor',
          ).key,
          'parking',
        );
        expect(
          IconHelper.resolveSpec(
            iconName: null,
            categoryName: 'Jajan Es Krim',
          ).key,
          'ice_cream',
        );
        expect(
          IconHelper.resolveSpec(
            iconName: 'help_outline',
            categoryName: 'Tak Dikenal',
          ).key,
          'category',
        );
      },
    );

    test('retains all legacy icon keys and exposes non-empty pickerGroups', () {
      const legacyKeys = [
        'money',
        'payment',
        'local_grocery_store',
        'local_dining',
        'house',
        'network_cell',
        'router',
        'power',
        'real_estate_agent',
        'medical_services',
        'sports',
        'theaters',
        'casino',
        'auto_stories',
        'computer',
        'face',
        'business',
        'laptop',
        'robot',
        'trending_up',
        'arrow_upward',
        'thumb_up',
        'star',
        'workspace_premium',
        'trending_down',
        'arrow_downward',
        'remove_circle',
        'more_horiz',
        'help_outline',
        'toys',
      ];
      for (final key in legacyKeys) {
        final spec = IconHelper.getSpec(key);
        expect(spec.key, key);
        expect(spec.emoji, isNotEmpty);
        expect(IconHelper.getIcon(key), isA<IconData>());
      }

      expect(IconHelper.pickerGroups, hasLength(7));
      for (final group in IconHelper.pickerGroups) {
        expect(IconHelper.getPickerSpecs(group: group), isNotEmpty);
      }
      expect(IconHelper.getAllIcons(), isNotEmpty);
      expect(IconHelper.getIconsByCategory().keys, IconHelper.pickerGroups);
    });
  });
}
