import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:http/http.dart' as http;

import '../../domain/models/regional_market.dart';

/// Detects the user's country via first-party Cloudflare trace (`smartmyanmarfonts.com`)
/// and public CORS-enabled HTTPS IP geolocation fallbacks, mapping ONLY to the 6 supported
/// markets (`MM, TH, MY, SG, KR, JP`) with instant offline UTC+06:30 fallback for Myanmar.
class IpGeolocationService {
  IpGeolocationService({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  final http.Client _client;

  static const _firstPartyCfTraceEndpoint =
      'https://smartmyanmarfonts.com/cdn-cgi/trace';
  static const _primaryIpEndpoint = 'https://api.country.is/';
  static const _fallbackIpEndpoint = 'https://get.geojs.io/v1/ip/country.json';

  Future<IpLocationResult> detectCountry() async {
    // 1. First-party same-origin Cloudflare edge trace (No-VPN friendly in Myanmar).
    try {
      final res = await _client
          .get(Uri.parse(_firstPartyCfTraceEndpoint))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final fields = <String, String>{};
        for (final line in res.body.split('\n')) {
          final sep = line.indexOf('=');
          if (sep > 0) {
            fields[line.substring(0, sep).trim()] =
                line.substring(sep + 1).trim();
          }
        }
        final iso = (fields['loc'] ?? '').toUpperCase();
        final ip = fields['ip'] ?? '';
        if (iso.isNotEmpty && iso != 'XX' && iso != 'T1') {
          return _buildLiveResult(iso: iso, ip: ip, rawName: iso);
        }
      }
    } catch (_) {
      // Fall through to secondary HTTPS geolocation mirrors.
    }

    // 2. Fallback live IP detection via CORS-enabled public HTTPS endpoints.
    for (final endpoint in const [_primaryIpEndpoint, _fallbackIpEndpoint]) {
      try {
        final res = await _client
            .get(Uri.parse(endpoint))
            .timeout(const Duration(seconds: 3));
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            final iso = (decoded['country'] as String?)?.trim().toUpperCase() ?? '';
            final ip = (decoded['ip'] as String?)?.trim() ?? '';
            final rawName = (decoded['name'] as String?)?.trim() ?? iso;
            if (iso.isNotEmpty) {
              return _buildLiveResult(iso: iso, ip: ip, rawName: rawName);
            }
          }
        }
      } catch (_) {
        // Try next fallback endpoint or offline detection below.
      }
    }

    // 3. Offline heuristic fallback: UTC+06:30 uniquely identifies Myanmar,
    //    or check locale country code if within the 6 supported countries.
    final offlineCountry = inferOfflineCountry();
    return IpLocationResult(
      rawCountryCode: offlineCountry.isoCode,
      rawCountryName: offlineCountry.nameMm,
      matchedCountry: offlineCountry,
      effectiveCountry: offlineCountry,
      isFromLiveIp: false,
      statusSummaryMm:
          'Offline (${offlineCountry.flag} ${offlineCountry.nameMm} • ${offlineCountry.currencyCode})',
    );
  }

  IpLocationResult _buildLiveResult({
    required String iso,
    required String ip,
    required String rawName,
  }) {
    final matched = SupportedMarketCountry.fromIsoCode(iso);
    if (matched != null) {
      return IpLocationResult(
        detectedIp: ip,
        rawCountryCode: iso,
        rawCountryName: rawName,
        matchedCountry: matched,
        effectiveCountry: matched,
        isFromLiveIp: true,
        statusSummaryMm: ip.isNotEmpty
            ? 'IP ($ip) → ${matched.flag} ${matched.nameMm} (${matched.currencyCode})'
            : '${matched.flag} ${matched.nameMm} (${matched.currencyCode})',
      );
    }
    return IpLocationResult(
      detectedIp: ip,
      rawCountryCode: iso,
      rawCountryName: rawName,
      matchedCountry: null,
      effectiveCountry: SupportedMarketCountry.mm,
      isFromLiveIp: true,
      statusSummaryMm:
          'IP ($iso) သည် ၆ နိုင်ငံပြင်ပဖြစ်၍ 🇲🇲 မြန်မာ (MMK) ဖြင့် ပြသထားသည်',
    );
  }

  /// Infers supported country when IP APIs are unreachable offline.
  SupportedMarketCountry inferOfflineCountry({
    Duration? timeZoneOffset,
    String? localeCountryCode,
    String? localeLanguageCode,
  }) {
    final offsetMin =
        (timeZoneOffset ?? DateTime.now().timeZoneOffset).inMinutes;
    if (offsetMin == 390) return SupportedMarketCountry.mm;

    final locale = PlatformDispatcher.instance.locale;
    final countryCode =
        (localeCountryCode ?? locale.countryCode ?? '').toUpperCase();
    final lang = (localeLanguageCode ?? locale.languageCode).toLowerCase();

    final fromLocale = SupportedMarketCountry.fromIsoCode(countryCode);
    if (fromLocale != null) return fromLocale;

    if (offsetMin == 540) {
      if (lang == 'ko') return SupportedMarketCountry.kr;
      if (lang == 'ja') return SupportedMarketCountry.jp;
    }
    if (lang == 'th' && offsetMin == 420) return SupportedMarketCountry.th;
    return SupportedMarketCountry.mm;
  }
}
