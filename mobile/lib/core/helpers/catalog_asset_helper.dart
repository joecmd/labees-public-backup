import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/helpers/image_url_helper.dart';

/// Curated images bundled with the app. They mirror the catalogue references
/// used by the backend and keep the storefront photographic when legacy
/// staging records still point at missing `/uploads/...` files.
class CatalogAssets {
  static const String _base = 'assets/images/catalog';

  static String _asset(String name) => '$_base/$name.webp';

  static bool hasUsableRemoteImage(String? value) {
    final url = value?.trim().toLowerCase() ?? '';
    return url.isNotEmpty &&
        !url.contains('example.com/') &&
        !url.startsWith('/uploads/');
  }

  static List<String> productImages(String name, {String? brandName}) {
    final key = name.trim().toLowerCase();
    const exact = <String, List<String>>{
      'classic black abaya': ['abaya-02', 'abaya-03'],
      'embroidered navy abaya': ['abaya-01', 'abaya-03'],
      'embroidered open abaya': ['abaya-01', 'abaya-03'],
      'satin wrap abaya': ['abaya-05', 'abaya-01'],
      'premium silk dress': ['dress-01', 'dress-05'],
      'pleated maxi dress': ['dress-05', 'dress-01'],
      'evening gown': ['dress-03', 'dress-05'],
      'everyday linen set': ['linenset-06', 'linenset-05'],
      'relaxed knit top': ['women-04', 'women-06'],
      'white cotton thobe': ['thobe-02', 'thobe-01'],
      'beige summer thobe': ['beigethobe-01', 'beigethobe-06'],
      'tailored blazer': ['menswear-02', 'menswear-06'],
      'formal dress shirt': ['men-07', 'menswear-04'],
      'cotton polo shirt': ['polo-01', 'polo-03'],
      'everyday chinos': ['chinos-01', 'chinos-02'],
      'boys casual t-shirt': ['boys-01', 'boys-05'],
      'boys co-ord set': ['boys-02', 'boys-03'],
      'girls party dress': ['kids-07', 'kids-05'],
      'girls co-ord set': ['kids-05', 'kids-03'],
      'baby soft romper': ['kids-08', 'kids-06'],
      'colorful kids backpack': ['kids-03', 'kids-05'],
      'silk hijab collection': ['hijab-01', 'hijab-03'],
      'everyday jersey hijab': ['hijab-02', 'hijab-05'],
      'layered modest set': ['women-06', 'women-03'],
      'comfort walk sneakers': ['sneakers-03', 'sneakers-04'],
      'retro court sneakers': ['sneakers-05', 'sneakers-06'],
      'classic stiletto heels': ['heels-03', 'heels-05'],
      'summer strap sandals': ['sandals-03', 'sandals-06'],
      'gold plated necklace set': ['necklace-01', 'necklace-02'],
      'crystal drop earrings': ['earrings-04', 'earrings-05'],
      'layered charm bracelet': ['bracelet-03', 'bracelet-01'],
      'leather crossbody bag': ['crossbody-02', 'crossbody-03'],
      'structured tote bag': ['tote-02', 'tote-04'],
      'evening clutch': ['clutch-02', 'clutch-01'],
      'luxury handbag collection': ['handbag-01', 'handbag-08'],
      'natural glow foundation': ['foundation-01', 'foundation-05'],
      'vibrant lipstick collection': ['lipstick-01', 'lipstick-06'],
      'vibrant lipstick set': ['lipstick-01', 'lipstick-06'],
      'hydrating face serum': ['serum-03', 'serum-04'],
      'nourishing body cream': ['cream-03', 'cream-02'],
      't shirt': ['men-01', 'men-04'],
      'sweet shirt': ['menswear-01', 'menswear-04'],
      'arabic calligraphy wall art': ['jewelry-02', 'bracelet-01'],
    };
    final match = exact[key];
    if (match != null) return match.map(_asset).toList();

    final combined = '$key ${brandName?.toLowerCase() ?? ''}';
    if (_containsAny(combined, ['abaya'])) {
      return [_asset('abaya-02'), _asset('abaya-01')];
    }
    if (_containsAny(combined, ['dress', 'gown'])) {
      return [_asset('dress-01'), _asset('dress-05')];
    }
    if (_containsAny(combined, ['kid', 'boy', 'girl', 'baby'])) {
      return [_asset('kids-05'), _asset('boys-02')];
    }
    if (_containsAny(combined, ['bag', 'tote', 'clutch', 'backpack'])) {
      return [_asset('handbag-01'), _asset('handbag-08')];
    }
    if (_containsAny(combined, ['shoe', 'sneaker', 'heel', 'sandal'])) {
      return [_asset('sneakers-03'), _asset('sandals-03')];
    }
    if (_containsAny(combined, ['jewel', 'necklace', 'earring', 'bracelet'])) {
      return [_asset('necklace-01'), _asset('jewelry-02')];
    }
    if (_containsAny(combined, [
      'beauty',
      'lip',
      'serum',
      'cream',
      'foundation',
    ])) {
      return [_asset('beauty-02'), _asset('lipstick-01')];
    }
    if (_containsAny(combined, ['thobe', 'men', 'shirt', 'polo'])) {
      return [_asset('men-02'), _asset('menswear-02')];
    }
    if (_containsAny(combined, ['hijab', 'modest', 'scarf'])) {
      return [_asset('hijab-01'), _asset('hijab-03')];
    }

    const pool = ['women-03', 'menswear-01', 'kids-05', 'handbag-01'];
    final index =
        key.codeUnits.fold<int>(0, (sum, unit) => sum + unit) % pool.length;
    return [_asset(pool[index]), _asset(pool[(index + 1) % pool.length])];
  }

  static String category({String? slug, String? name}) {
    final value = '${slug ?? ''} ${name ?? ''}'.toLowerCase();
    if (_containsAny(value, ['shop all women', 'women'])) {
      return _asset('women-03');
    }
    if (_containsAny(value, ['swim'])) return _asset('women-08');
    if (_containsAny(value, ['outerwear', 'jacket', 'coat', 'blazer'])) {
      return _asset(value.contains('men') ? 'menswear-02' : 'women-06');
    }
    if (_containsAny(value, ['shawl', 'scarf'])) return _asset('hijab-03');
    if (_containsAny(value, ['kaftan'])) return _asset('abaya-01');
    if (_containsAny(value, ['top men', 'men top'])) {
      return _asset('men-01');
    }
    if (_containsAny(value, ['top'])) return _asset('women-04');
    if (_containsAny(value, ['co-ord', 'coord', 'set'])) {
      return _asset('linenset-06');
    }
    if (_containsAny(value, ['bottom', 'trouser', 'pants'])) {
      return _asset('chinos-01');
    }
    if (_containsAny(value, ['activewear', 'active', 'sport'])) {
      return _asset(value.contains('men') ? 'menswear-01' : 'women-08');
    }
    if (_containsAny(value, ['women', 'abaya', 'dress', 'luxury'])) {
      return _asset('women-03');
    }
    if (_containsAny(value, ['men', 'thobe', 'formal', 'casual'])) {
      return _asset('men-02');
    }
    if (_containsAny(value, ['kid', 'boy', 'girl', 'baby'])) {
      return _asset('kids-05');
    }
    if (_containsAny(value, [
      'modest',
      'hijab',
      'scarf',
      'lingerie',
      'sleep',
    ])) {
      return _asset('hijab-01');
    }
    if (_containsAny(value, ['foot', 'shoe', 'sneaker', 'heel', 'sandal'])) {
      return _asset('sandals-01');
    }
    if (_containsAny(value, ['accessor', 'bag', 'purse'])) {
      return _asset('handbag-01');
    }
    if (_containsAny(value, ['beauty', 'makeup', 'skin'])) {
      return _asset('beauty-02');
    }
    if (_containsAny(value, ['jewel', 'gift', 'occasion'])) {
      return _asset('jewelry-02');
    }
    if (_containsAny(value, ['home', 'living'])) return _asset('linenset-05');
    return _asset('women-04');
  }

  static String brand(String? name) {
    final value = name?.toLowerCase() ?? '';
    if (value.contains('elegant')) return _asset('abaya-02');
    if (value.contains('desert rose')) return _asset('dress-01');
    if (value.contains('najma')) return _asset('necklace-02');
    if (value.contains('noor') && value.contains('modest')) {
      return _asset('hijab-01');
    }
    if (value.contains('noor')) return _asset('thobe-02');
    if (value.contains('shams')) return _asset('beauty-02');
    if (value.contains('rimal')) return _asset('kids-05');
    if (value.contains('yasmin')) return _asset('sandals-01');
    if (value.contains('barakah')) return _asset('handbag-01');
    if (value.contains('zahra')) return _asset('linenset-05');
    return _asset('women-03');
  }

  static String banner(int index) {
    const banners = [
      '$_base/banner-hero.jpg',
      '$_base/banner-lookbook.webp',
      '$_base/banner-dress.jpg',
      '$_base/banner-bags.webp',
    ];
    return banners[index % banners.length];
  }

  static bool _containsAny(String value, List<String> terms) =>
      terms.any(value.contains);
}

class CatalogAssetImage extends StatelessWidget {
  const CatalogAssetImage({
    super.key,
    required this.imageUrl,
    required this.fallbackAsset,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });

  final String? imageUrl;
  final String fallbackAsset;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Image.asset(
      fallbackAsset,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
    );

    if (!CatalogAssets.hasUsableRemoteImage(imageUrl)) return fallback();
    return CachedNetworkImage(
      imageUrl: ImageHelper.getFullImageUrl(imageUrl),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      placeholder: (_, _) => fallback(),
      errorWidget: (_, _, _) => fallback(),
    );
  }
}
